import '../../../../core/typedefs/typedefs.dart';
import '../entities/article.dart';
import '../entities/category.dart';

abstract interface class EncyclopediaRepository {
  ResultFuture<List<Category>> getCategories();

  ResultFuture<List<Article>> getArticlesByCategory(String categoryId);

  ResultFuture<Article> getArticle(String id);

  ResultFuture<List<Article>> getArticlesByIds(List<String> ids);

  /// Published articles by title, at most [limit] (Surprise me).
  ResultFuture<List<Article>> getPublishedArticles({int limit = 200});
}
