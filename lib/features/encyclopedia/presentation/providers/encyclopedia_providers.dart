import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/typedefs/typedefs.dart';
import '../../../../shared/providers/firebase_providers.dart';
import '../../data/datasources/encyclopedia_remote_datasource.dart';
import '../../data/repositories/encyclopedia_repository_impl.dart';
import '../../domain/entities/article.dart';
import '../../domain/entities/category.dart';
import '../../domain/repositories/encyclopedia_repository.dart';

final encyclopediaDataSourceProvider = Provider(
  (ref) => EncyclopediaRemoteDataSource(ref.watch(firestoreProvider)),
);

final encyclopediaRepositoryProvider = Provider<EncyclopediaRepository>(
  (ref) => EncyclopediaRepositoryImpl(ref.watch(encyclopediaDataSourceProvider)),
);

/// Content is public and changes rarely, so these are one-shot reads rather
/// than live listeners. Categories stay cached for the app's lifetime.
final categoriesProvider = FutureProvider<List<Category>>(
  (ref) async =>
      (await ref.watch(encyclopediaRepositoryProvider).getCategories())
          .getOrThrow(),
);

/// Looks a category up from the cached list; `null` if unknown.
final categoryProvider = Provider.family<Category?, String>((ref, id) {
  final categories = ref.watch(categoriesProvider).value ?? const [];
  for (final c in categories) {
    if (c.id == id) return c;
  }
  return null;
});

final articlesInCategoryProvider =
    FutureProvider.autoDispose.family<List<Article>, String>(
  (ref, categoryId) async => (await ref
          .watch(encyclopediaRepositoryProvider)
          .getArticlesByCategory(categoryId))
      .getOrThrow(),
);

final articleProvider = FutureProvider.autoDispose.family<Article, String>(
  (ref, id) async =>
      (await ref.watch(encyclopediaRepositoryProvider).getArticle(id))
          .getOrThrow(),
);

/// The "keep exploring" trail at the end of an article.
final relatedArticlesProvider =
    FutureProvider.autoDispose.family<List<Article>, String>((ref, id) async {
  final article = await ref.watch(articleProvider(id).future);
  return (await ref
          .watch(encyclopediaRepositoryProvider)
          .getArticlesByIds(article.relatedIds))
      .getOrThrow();
});
