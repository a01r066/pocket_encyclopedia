import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure_mapper.dart';
import '../../../../core/locale/content_language.dart';
import '../../../../core/riverpod/cache_for.dart';
import '../../../../core/typedefs/typedefs.dart';
import '../../../../shared/providers/firebase_providers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../encyclopedia/domain/entities/article.dart';
import '../../../encyclopedia/presentation/providers/encyclopedia_providers.dart';
import '../../data/collections_remote_datasource.dart';
import '../../domain/article_collection.dart';

final collectionsRemoteProvider = Provider(
  (ref) => CollectionsRemoteDataSource(
    ref.watch(firestoreProvider),
    language: ref.watch(contentLanguageProvider),
  ),
);

/// Published collections in editor order.
final collectionsProvider = FutureProvider.autoDispose<List<ArticleCollection>>((ref) async {
  try {
    final list = await ref.watch(collectionsRemoteProvider).getCollections();
    ref.cacheFor(const Duration(minutes: 10));
    return list;
  } catch (e, st) {
    throw mapToFailure(e, st);
  }
});

final collectionProvider = FutureProvider.autoDispose.family<ArticleCollection?, String>((ref, id) async {
  final all = await ref.watch(collectionsProvider.future);
  return all.where((c) => c.id == id).firstOrNull;
});

/// A collection's published articles in its order (missing ones skipped).
final collectionArticlesProvider = FutureProvider.autoDispose.family<List<Article>, String>((ref, id) async {
  final c = await ref.watch(collectionProvider(id).future);
  if (c == null || c.articleIds.isEmpty) return const [];
  final found = (await ref.watch(encyclopediaRepositoryProvider).getArticlesByIds(c.articleIds)).getOrThrow();
  final byId = {for (final a in found) a.id: a};
  ref.cacheFor(const Duration(minutes: 5));
  return [for (final aid in c.articleIds) ?byId[aid]];
});

/// The signed-in reader's saved collections (empty for guests).
final savedCollectionsProvider = StreamProvider<List<SavedCollection>>((ref) {
  final uid = ref.watch(currentUserProvider.select((u) => u?.uid));
  if (uid == null) return Stream.value(const []);
  return ref.watch(collectionsRemoteProvider).watchSaved(uid);
});

final isCollectionSavedProvider = Provider.family<bool, String>(
  (ref, id) => ref.watch(
    savedCollectionsProvider.select((s) => s.value?.any((c) => c.collectionId == id) ?? false),
  ),
);
