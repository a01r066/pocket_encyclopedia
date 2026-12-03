import '../../../../core/typedefs/typedefs.dart';
import '../entities/bookmark.dart';

abstract interface class BookmarksRepository {
  /// Emits `Failure`s as stream errors.
  Stream<List<Bookmark>> watchBookmarks(String uid);

  ResultVoid add(String uid, Bookmark bookmark);

  ResultVoid remove(String uid, String articleId);
}
