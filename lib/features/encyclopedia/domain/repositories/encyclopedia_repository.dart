import '../../../../core/typedefs/typedefs.dart';
import '../entities/article.dart';
import '../entities/category.dart';

abstract interface class EncyclopediaRepository {
  ResultFuture<List<Category>> getCategories();

  ResultFuture<List<Article>> getArticlesByCategory(String categoryId);

  /// Published articles in a subject and its sub-subjects, by title.
  ResultFuture<List<Article>> getArticlesByCategories(List<String> categoryIds);

  ResultFuture<Article> getArticle(String id);

  /// Published articles with a date, oldest first (Timeline).
  ResultFuture<List<Article>> getDatedArticles();

  /// Published articles with a place (Map).
  ResultFuture<List<Article>> getPlacedArticles();

  /// Published articles whose connections point at [id].
  ResultFuture<List<Article>> getArticlesConnectedTo(String id);

  ResultFuture<List<Article>> getArticlesByIds(List<String> ids);

  /// Published articles by title, at most [limit] (Surprise me).
  ResultFuture<List<Article>> getPublishedArticles({int limit = 200});

  /// Most recently edited published articles (Explore).
  ResultFuture<List<Article>> getRecentlyUpdated({int limit = 12});
}
