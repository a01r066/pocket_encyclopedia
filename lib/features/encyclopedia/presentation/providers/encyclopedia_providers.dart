import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/locale/content_language.dart';
import '../../../../core/riverpod/cache_for.dart';
import '../../../../core/typedefs/typedefs.dart';
import '../../../../shared/providers/firebase_providers.dart';
import '../../../field_guides/presentation/providers/field_guides_providers.dart';
import '../../data/datasources/encyclopedia_remote_datasource.dart';
import '../../data/repositories/encyclopedia_repository_impl.dart';
import '../../domain/entities/article.dart';
import '../../domain/entities/category.dart';
import '../../domain/repositories/encyclopedia_repository.dart';

final encyclopediaDataSourceProvider = Provider(
  (ref) => EncyclopediaRemoteDataSource(
    ref.watch(firestoreProvider),
    language: ref.watch(contentLanguageProvider),
  ),
);

final encyclopediaRepositoryProvider = Provider<EncyclopediaRepository>(
  (ref) => EncyclopediaRepositoryImpl(
    ref.watch(encyclopediaDataSourceProvider),
    offline: ref.watch(offlineArticleSourceProvider),
  ),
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

/// Top-level subjects (Explore grid, search filters).
final topCategoriesProvider = Provider<List<Category>>(
  (ref) => (ref.watch(categoriesProvider).value ?? const <Category>[]).topLevel,
);

/// Sub-subjects of [id], in order.
final subCategoriesProvider = Provider.family<List<Category>, String>(
  (ref, id) => (ref.watch(categoriesProvider).value ?? const <Category>[]).childrenOf(id),
);

/// Articles of a subject page: the subject and its sub-subjects.
final articlesInCategoryProvider = FutureProvider.autoDispose
    .family<List<Article>, String>((ref, categoryId) async {
      final all = await ref.watch(categoriesProvider.future);
      final articles =
          (await ref
                  .watch(encyclopediaRepositoryProvider)
                  .getArticlesByCategories(all.familyOf(categoryId)))
              .getOrThrow();
      ref.cacheFor(const Duration(minutes: 2));
      return articles;
    });

/// Kept for 5 minutes after leaving, so going back, Keep exploring and
/// previews reopen it without another read.
final articleProvider = FutureProvider.autoDispose.family<Article, String>((
  ref,
  id,
) async {
  final article =
      (await ref.watch(encyclopediaRepositoryProvider).getArticle(id))
          .getOrThrow();
  ref.cacheFor(const Duration(minutes: 5));
  return article;
});

/// How many articles the "keep exploring" trail shows at most.
const keepExploringSize = 6;

/// The "keep exploring" trail at the end of an article: the editors' related
/// articles first, then, while there are fewer than [keepExploringSize],
/// other articles from the same subject.
final relatedArticlesProvider = FutureProvider.autoDispose
    .family<List<Article>, String>((ref, id) async {
      final article = await ref.watch(articleProvider(id).future);
      final repository = ref.watch(encyclopediaRepositoryProvider);
      final curated = article.relatedIds.isEmpty
          ? const <Article>[]
          : (await repository.getArticlesByIds(article.relatedIds))
                .getOrThrow();
      final related = fillRelated(
        article,
        curated,
        article.categoryId.isEmpty || curated.length >= keepExploringSize
            ? const []
            : (await repository.getArticlesByCategory(article.categoryId))
                  .fold((_) => const [], (list) => list),
      );
      ref.cacheFor(const Duration(minutes: 5));
      return related;
    });

/// Curated related articles in the editors' order, topped up from
/// [sameSubject] without repeats or the article itself.
List<Article> fillRelated(
  Article article,
  List<Article> curated,
  List<Article> sameSubject,
) {
  final seen = <String>{article.id};
  final out = <Article>[];
  for (final a in [...curated, ...sameSubject]) {
    if (out.length >= keepExploringSize) break;
    if (seen.add(a.id)) out.add(a);
  }
  return out;
}
