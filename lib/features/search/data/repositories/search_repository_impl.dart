import 'package:dartz/dartz.dart';

import '../../../../core/error/failure_mapper.dart';
import '../../../../core/typedefs/typedefs.dart';
import '../../../encyclopedia/data/models/article_model.dart';
import '../../../encyclopedia/domain/entities/article.dart';
import '../../domain/entities/search_query.dart';
import '../../domain/repositories/search_repository.dart';
import '../datasources/search_remote_datasource.dart';

class SearchRepositoryImpl implements SearchRepository {
  SearchRepositoryImpl(this._remote);

  final SearchRemoteDataSource _remote;

  @override
  ResultFuture<List<Article>> search(SearchQuery query) async {
    if (query.isEmpty) return const Right([]);
    try {
      final models = await _remote.searchArticles(query.terms);
      return Right([for (final m in rankByRelevance(models, query)) m.toEntity()]);
    } catch (e, st) {
      return Left(mapToFailure(e, st));
    }
  }

  /// More matching keywords first; a keyword in the title counts double.
  /// Ties keep alphabetical order so results are stable between keystrokes.
  static List<ArticleModel> rankByRelevance(
    List<ArticleModel> models,
    SearchQuery query,
  ) {
    int score(ArticleModel m) {
      final terms = m.searchTerms.toSet();
      final titleWords = SearchQuery.parse(m.title).terms.toSet();
      var s = 0;
      for (final t in query.terms) {
        if (terms.contains(t)) s += 1;
        if (titleWords.contains(t)) s += 2;
      }
      return s;
    }

    final scored = [for (final m in models) (model: m, score: score(m))]
      ..sort((a, b) {
        final byScore = b.score.compareTo(a.score);
        return byScore != 0
            ? byScore
            : a.model.title.toLowerCase().compareTo(b.model.title.toLowerCase());
      });
    return [for (final s in scored) s.model];
  }
}
