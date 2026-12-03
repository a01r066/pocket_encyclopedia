import 'package:dartz/dartz.dart';

import '../../../../core/error/failure_mapper.dart';
import '../../../../core/typedefs/typedefs.dart';
import '../../domain/entities/bookmark.dart';
import '../../domain/repositories/bookmarks_repository.dart';
import '../datasources/bookmarks_remote_datasource.dart';
import '../models/bookmark_model.dart';

class BookmarksRepositoryImpl implements BookmarksRepository {
  BookmarksRepositoryImpl(this._remote);

  final BookmarksRemoteDataSource _remote;

  @override
  Stream<List<Bookmark>> watchBookmarks(String uid) => _remote
      .watchBookmarks(uid)
      .map((models) => [for (final m in models) m.toEntity()])
      .handleError((Object e, StackTrace st) => throw mapToFailure(e, st));

  @override
  ResultVoid add(String uid, Bookmark bookmark) async {
    try {
      await _remote.add(
        uid,
        BookmarkModel(
          articleId: bookmark.articleId,
          title: bookmark.title,
          categoryId: bookmark.categoryId,
        ),
      );
      return const Right(unit);
    } catch (e, st) {
      return Left(mapToFailure(e, st));
    }
  }

  @override
  ResultVoid remove(String uid, String articleId) async {
    try {
      await _remote.remove(uid, articleId);
      return const Right(unit);
    } catch (e, st) {
      return Left(mapToFailure(e, st));
    }
  }
}
