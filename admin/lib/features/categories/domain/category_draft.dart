import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/model/localized_text.dart';

part 'category_draft.freezed.dart';

/// Icon names the app knows (CategoryIcon in the app; ICONS in the importer).
const categoryIcons = [
  'space', 'earth', 'living_world', 'human_body', 'history', 'science', 'culture', 'other',
];

@freezed
abstract class CategoryDraft with _$CategoryDraft {
  const factory CategoryDraft({
    required String id,
    @Default(LocalizedText.empty) LocalizedText title,
    @Default(LocalizedText.empty) LocalizedText description,
    @Default('other') String icon,
    @Default('#3D6B7D') String accent,
    @Default(0) int order,
    String? packageId,
    Timestamp? updatedAt,
    String? updatedBy,
    @Default({}) Map<String, dynamic> otherI18n,
    @Default({}) Map<String, dynamic> passthrough,
  }) = _CategoryDraft;
}
