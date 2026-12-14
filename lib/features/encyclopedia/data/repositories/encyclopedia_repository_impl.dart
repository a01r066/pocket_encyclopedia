import 'package:dartz/dartz.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_mapper.dart';
import '../../../../core/typedefs/typedefs.dart';
import '../../domain/entities/article.dart';
import '../../domain/entities/category.dart';
import '../../domain/repositories/encyclopedia_repository.dart';
import '../models/article_model.dart';
import '../datasources/encyclopedia_remote_datasource.dart';
import '../datasources/offline_article_source.dart';

class EncyclopediaRepositoryImpl implements EncyclopediaRepository {
  // ignore: prefer_initializing_formals
  EncyclopediaRepositoryImpl(this._remote, {OfflineArticleSource? offline}) : _offline = offline;

  final EncyclopediaRemoteDataSource _remote;
  final OfflineArticleSource? _offline;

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
  ResultFuture<List<Article>> getArticlesByCategories(List<String> categoryIds) async {
    try {
      final models = await _remote.getArticlesByCategories(categoryIds);
      return Right([for (final m in models) m.toEntity()]);
    } catch (e, st) {
      return Left(mapToFailure(e, st));
    }
  }

  @override
  ResultFuture<List<Article>> getDatedArticles() => _list(_remote.getDatedArticles);

  @override
  ResultFuture<List<Article>> getPlacedArticles() => _list(_remote.getPlacedArticles);

  @override
  ResultFuture<List<Article>> getArticlesConnectedTo(String id) => _list(() => _remote.getArticlesConnectedTo(id));

  ResultFuture<List<Article>> _list(Future<List<ArticleModel>> Function() load) async {
    try {
      final models = await load();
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
      final failure = mapToFailure(e, st);
      // Offline (or the server is unreachable): a downloaded field guide may
      // have it. "Not found" stays not found.
      if (failure is NetworkFailure) {
        if (await _savedArticle(id) case final saved?) return Right(saved);
      }
      return Left(failure);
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

  @override
  ResultFuture<List<Article>> getPublishedArticles({int limit = 200}) async {
    try {
      final models = await _remote.getPublishedArticles(limit: limit);
      return Right([for (final m in models) m.toEntity()]);
    } catch (e, st) {
      return Left(mapToFailure(e, st));
    }
  }

  @override
  ResultFuture<List<Article>> getRecentlyUpdated({int limit = 12}) async {
    try {
      final models = await _remote.getRecentlyUpdated(limit: limit);
      return Right([for (final m in models) m.toEntity()]);
    } catch (e, st) {
      return Left(mapToFailure(e, st));
    }
  }

  Future<Article?> _savedArticle(String id) async {
    try {
      final raw = await _offline?.rawArticle(id);
      return raw == null ? null : _remote.articleFromRaw(raw).toEntity();
    } catch (_) {
      return null;
    }
  }
}
