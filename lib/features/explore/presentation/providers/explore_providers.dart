import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure_mapper.dart';
import '../../../../core/riverpod/cache_for.dart';
import '../../../../core/typedefs/typedefs.dart';
import '../../../../shared/providers/firebase_providers.dart';
import '../../../encyclopedia/domain/entities/article.dart';
import '../../../encyclopedia/presentation/providers/encyclopedia_providers.dart';
import '../../data/explore_remote_datasource.dart';
import '../../domain/explore_models.dart';

final exploreRemoteProvider = Provider(
  (ref) => ExploreRemoteDataSource(ref.watch(firestoreProvider)),
);

final exploreConfigProvider = FutureProvider.autoDispose<ExploreConfig>((ref) async {
  try {
    final config = await ref.watch(exploreRemoteProvider).getConfig();
    ref.cacheFor(const Duration(minutes: 10));
    return config;
  } catch (e, st) {
    throw mapToFailure(e, st);
  }
});

/// Articles for [ids] in that order; ids that are missing or unpublished
/// are skipped.
Future<List<Article>> _inOrder(Ref ref, List<String> ids) async {
  if (ids.isEmpty) return const [];
  final found = (await ref.read(encyclopediaRepositoryProvider).getArticlesByIds(ids)).getOrThrow();
  final byId = {for (final a in found) a.id: a};
  return [for (final id in ids) ?byId[id]];
}

/// The articles of one Explore [ExploreSection], in display order.
final exploreSectionProvider = FutureProvider.autoDispose.family<List<Article>, ExploreSection>(
  (ref, section) async {
    final repo = ref.watch(encyclopediaRepositoryProvider);
    final List<Article> result;
    switch (section) {
      case ExploreSection.featured:
        final id = (await ref.watch(exploreConfigProvider.future)).featuredId;
        result = await _inOrder(ref, [?id]);
      case ExploreSection.editorsPicks:
        result = await _inOrder(ref, (await ref.watch(exploreConfigProvider.future)).editorsPickIds);
      case ExploreSection.trending:
        try {
          result = await _inOrder(ref, await ref.watch(exploreRemoteProvider).getTrendingIds());
        } catch (e, st) {
          throw mapToFailure(e, st);
        }
      case ExploreSection.recentlyUpdated:
        result = (await repo.getRecentlyUpdated(limit: 12)).getOrThrow();
    }
    ref.cacheFor(const Duration(minutes: 10));
    return result;
  },
);

/// The one featured article, or null when none is chosen.
final featuredArticleProvider = FutureProvider.autoDispose<Article?>((ref) async {
  final list = await ref.watch(exploreSectionProvider(ExploreSection.featured).future);
  return list.firstOrNull;
});
