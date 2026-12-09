import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../core/clock/clock.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_mapper.dart';
import '../../../../core/locale/content_language.dart';
import '../../../../core/riverpod/cache_for.dart';
import '../../../../shared/providers/firebase_providers.dart';
import '../../../encyclopedia/data/datasources/offline_article_source.dart';
import '../../../encyclopedia/domain/entities/article.dart';
import '../../../encyclopedia/presentation/providers/encyclopedia_providers.dart';
import '../../../premium/presentation/providers/premium_providers.dart';
import '../../data/field_guides_remote_datasource.dart';
import '../../data/guide_images.dart';
import '../../data/guide_store.dart';
import '../../domain/field_guide.dart';

final fieldGuidesRemoteProvider = Provider(
  (ref) => FieldGuidesRemoteDataSource(
    ref.watch(firestoreProvider),
    language: ref.watch(contentLanguageProvider),
  ),
);

final guideStoreProvider = Provider<GuideStore>(
  (ref) => FileGuideStore(
    () async => Directory('${(await getApplicationSupportDirectory()).path}/field_guides'),
  ),
);

final guideImagesProvider = Provider<GuideImages>((ref) => CacheManagerGuideImages());

/// Published guides.
final fieldGuidesProvider = FutureProvider.autoDispose<List<FieldGuide>>((ref) async {
  try {
    final guides = await ref.watch(fieldGuidesRemoteProvider).getGuides();
    ref.cacheFor(const Duration(minutes: 10));
    return guides;
  } catch (e, st) {
    throw mapToFailure(e, st);
  }
});

@immutable
class GuideDownloadsState {
  const GuideDownloadsState({
    this.loaded = false,
    this.saved = const {},
    this.progress = const {},
    this.failedId,
  });

  final bool loaded;
  final Map<String, SavedGuide> saved;

  /// Guides downloading now: id → 0…1.
  final Map<String, double> progress;

  /// The last guide that failed to download, for a message.
  final String? failedId;

  GuideDownloadsState copyWith({
    bool? loaded,
    Map<String, SavedGuide>? saved,
    Map<String, double>? progress,
    String? failedId,
    bool clearFailed = false,
  }) =>
      GuideDownloadsState(
        loaded: loaded ?? this.loaded,
        saved: saved ?? this.saved,
        progress: progress ?? this.progress,
        failedId: clearFailed ? null : failedId ?? this.failedId,
      );
}

/// Saves guides (articles + pictures) on the device and removes them.
class GuideDownloadsNotifier extends Notifier<GuideDownloadsState> {
  GuideStore get _store => ref.read(guideStoreProvider);
  GuideImages get _images => ref.read(guideImagesProvider);

  @override
  GuideDownloadsState build() {
    Future.microtask(_load);
    return const GuideDownloadsState();
  }

  Future<void> _load() async {
    try {
      final index = await _store.index();
      if (ref.mounted) state = state.copyWith(loaded: true, saved: index);
    } catch (_) {
      if (ref.mounted) state = state.copyWith(loaded: true);
    }
  }

  /// Whether this reader may download [guide] now.
  bool canDownload(FieldGuide guide) => guide.free || ref.read(isPremiumProvider);

  /// Downloads (or updates) [guide]. Returns whether it worked.
  Future<bool> download(FieldGuide guide) async {
    if (state.progress.containsKey(guide.id) || !canDownload(guide)) return false;
    _progress(guide.id, 0.05, clearFailed: true);
    try {
      final articles = await ref
          .read(encyclopediaDataSourceProvider)
          .getRawArticlesByIds(guide.articleIds);
      if (articles.isEmpty) throw StateError('No published articles in ${guide.id}');
      _progress(guide.id, 0.3);

      final urls = <String>{
        ?guide.coverUrl,
        for (final a in articles) ?_heroUrl(a),
      }.toList();
      for (var i = 0; i < urls.length; i++) {
        try {
          await _images.fetch(urls[i]);
        } catch (_) {
          // A missing picture shouldn't stop the text being saved.
        }
        _progress(guide.id, 0.3 + 0.65 * (i + 1) / urls.length);
      }

      final saved = SavedGuide(
        id: guide.id,
        title: guide.title,
        description: guide.description,
        version: guide.version,
        free: guide.free,
        articleIds: [for (final a in articles) a['id'] as String],
        imageUrls: urls,
        savedAt: ref.read(clockProvider)(),
      );
      await _store.put(saved, articles);
      if (!ref.mounted) return true;
      state = state.copyWith(
        saved: {...state.saved, guide.id: saved},
        progress: {...state.progress}..remove(guide.id),
      );
      return true;
    } catch (_) {
      if (ref.mounted) {
        state = state.copyWith(
          progress: {...state.progress}..remove(guide.id),
          failedId: guide.id,
        );
      }
      return false;
    }
  }

  Future<void> remove(String guideId) async {
    final removed = state.saved[guideId];
    if (removed == null) return;
    await _store.delete(guideId);
    final rest = {...state.saved}..remove(guideId);
    final stillUsed = {for (final g in rest.values) ...g.imageUrls};
    for (final url in removed.imageUrls) {
      if (!stillUsed.contains(url)) {
        try {
          await _images.evict(url);
        } catch (_) {}
      }
    }
    if (ref.mounted) state = state.copyWith(saved: rest);
  }

  void clearFailure() {
    if (state.failedId != null) state = state.copyWith(clearFailed: true);
  }

  void _progress(String id, double value, {bool clearFailed = false}) {
    if (!ref.mounted) return;
    state = state.copyWith(
      progress: {...state.progress, id: value},
      clearFailed: clearFailed,
    );
  }

  static String? _heroUrl(Map<String, dynamic> article) {
    final hero = article['hero'];
    final url = hero is Map ? hero['imageUrl'] : null;
    return url is String && url.isNotEmpty ? url : null;
  }
}

final guideDownloadsProvider =
    NotifierProvider<GuideDownloadsNotifier, GuideDownloadsState>(GuideDownloadsNotifier.new);

/// Pictures kept with downloaded guides; image widgets read these from the
/// guide cache so they show offline.
final savedImageUrlsProvider = Provider<Set<String>>((ref) {
  final saved = ref.watch(guideDownloadsProvider.select((s) => s.saved));
  return {for (final g in saved.values) ...g.imageUrls};
});

/// Whether a saved guide may be read: free ones always, Premium ones while
/// Premium is on.
bool _readable(SavedGuide g, bool premium) => g.free || premium;

/// Serves articles from saved guides when the network can't.
class SavedGuidesArticleSource implements OfflineArticleSource {
  SavedGuidesArticleSource(this._store, this._premium);

  final GuideStore _store;
  final bool Function() _premium;

  @override
  Future<Map<String, dynamic>?> rawArticle(String id) async {
    final index = await _store.index();
    for (final g in index.values) {
      if (!g.articleIds.contains(id) || !_readable(g, _premium())) continue;
      if (await _store.article(g.id, id) case final raw?) return raw;
    }
    return null;
  }
}

final offlineArticleSourceProvider = Provider<OfflineArticleSource>(
  (ref) => SavedGuidesArticleSource(
    ref.watch(guideStoreProvider),
    () => ref.read(isPremiumProvider),
  ),
);

/// One guide: from the published list, or rebuilt from the saved copy when
/// the list can't load (offline). Null when unknown.
final fieldGuideProvider =
    FutureProvider.autoDispose.family<FieldGuide?, String>((ref, id) async {
  try {
    final guides = await ref.watch(fieldGuidesProvider.future);
    return guides.where((g) => g.id == id).firstOrNull;
  } catch (_) {
    final saved = ref.watch(guideDownloadsProvider.select((s) => s.saved[id]));
    if (saved == null) rethrow;
    return FieldGuide(
      id: saved.id,
      title: saved.title,
      description: saved.description,
      articleIds: saved.articleIds,
      free: saved.free,
      version: saved.version,
    );
  }
});

/// A guide's articles: from the network, or from the saved copy offline.
final guideArticlesProvider =
    FutureProvider.autoDispose.family<List<Article>, String>((ref, id) async {
  final guide = await ref.watch(fieldGuideProvider(id).future);
  if (guide == null) throw const NotFoundFailure('field guide');
  final result =
      await ref.watch(encyclopediaRepositoryProvider).getArticlesByIds(guide.articleIds);
  return result.fold(
    (failure) async {
      final saved = ref.read(guideDownloadsProvider).saved[id];
      if (saved == null || !_readable(saved, ref.read(isPremiumProvider))) throw failure;
      final store = ref.read(guideStoreProvider);
      final source = ref.read(encyclopediaDataSourceProvider);
      return [
        for (final articleId in saved.articleIds)
          if (await store.article(id, articleId) case final raw?)
            source.articleFromRaw(raw).toEntity(),
      ];
    },
    (articles) => articles,
  );
});
