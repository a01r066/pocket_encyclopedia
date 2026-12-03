import 'package:freezed_annotation/freezed_annotation.dart';

part 'bookmark.freezed.dart';

/// A saved article. Title and category are copied in so the Saved list
/// renders without fetching every article.
@freezed
abstract class Bookmark with _$Bookmark {
  const factory Bookmark({
    required String articleId,
    required String title,
    required String categoryId,
    DateTime? createdAt,
  }) = _Bookmark;
}
