import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/firestore/converters.dart';
import '../../domain/entities/bookmark.dart';

part 'bookmark_model.freezed.dart';
part 'bookmark_model.g.dart';

@freezed
abstract class BookmarkModel with _$BookmarkModel {
  const BookmarkModel._();

  const factory BookmarkModel({
    required String articleId,
    required String title,
    required String categoryId,
    /// Server-assigned; `null` in the brief window before the write lands.
    @TimestampConverter() DateTime? createdAt,
  }) = _BookmarkModel;

  factory BookmarkModel.fromJson(Map<String, dynamic> json) =>
      _$BookmarkModelFromJson(json);

  Bookmark toEntity() => Bookmark(
        articleId: articleId,
        title: title,
        categoryId: categoryId,
        createdAt: createdAt,
      );
}
