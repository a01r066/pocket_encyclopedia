import 'package:dartz/dartz.dart';

import '../../../../core/error/failure_mapper.dart';
import '../../../../core/typedefs/typedefs.dart';
import '../../domain/entities/article.dart';
import '../../domain/entities/category.dart';
import '../../domain/repositories/encyclopedia_repository.dart';
import '../datasources/encyclopedia_remote_datasource.dart';

class EncyclopediaRepositoryImpl implements EncyclopediaRepository {
  EncyclopediaRepositoryImpl(this._remote);

  final EncyclopediaRemoteDataSource _remote;

  @override
  ResultFuture<List<Category>> getCategories() async {
    try {
      final models = await _remote.getCategories();
      return Right([for (final m in models) m.toEntity()]);
    } catch (e, st) {
      return Left(mapToFailure(e, st));
    }
  }

  @override
  ResultFuture<List<Article>> getArticlesByCategory(String categoryId) async {
    try {
      final models = await _remote.getArticlesByCategory(categoryId);
      return Right([for (final m in models) m.toEntity()]);
    } catch (e, st) {
      return Left(mapToFailure(e, st));
    }
  }

  @override
  ResultFuture<Article> getArticle(String id) async {
    try {
      final model = await _remote.getArticle(id);
      return Right(model.toEntity());
    } catch (e, st) {
      return Left(mapToFailure(e, st));
    }
  }

  @override
  ResultFuture<List<Article>> getArticlesByIds(List<String> ids) async {
    try {
      final models = await _remote.getArticlesByIds(ids);
      return Right([for (final m in models) m.toEntity()]);
    } catch (e, st) {
      return Left(mapToFailure(e, st));
    }
  }
}
