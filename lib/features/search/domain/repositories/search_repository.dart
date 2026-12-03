import '../../../../core/typedefs/typedefs.dart';
import '../../../encyclopedia/domain/entities/article.dart';
import '../entities/search_query.dart';

abstract interface class SearchRepository {
  /// Published articles matching [query], most relevant first.
  ResultFuture<List<Article>> search(SearchQuery query);
}
