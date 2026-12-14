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

    /// The subject this one sits under (one level only); null at the top.
    String? parentId,
    String? packageId,
    Timestamp? updatedAt,
    String? updatedBy,
    @Default({}) Map<String, dynamic> otherI18n,
    @Default({}) Map<String, dynamic> passthrough,
  }) = _CategoryDraft;
}

/// Problem with [parentId] for [c] among [all] (null when fine): sub-subjects
/// go one level deep, so the parent must be top-level and [c] must have no
/// sub-subjects of its own.
String? parentProblem(CategoryDraft c, List<CategoryDraft> all) {
  final parentId = c.parentId;
  if (parentId == null) return null;
  if (parentId == c.id) return 'A subject cannot sit under itself.';
  final parent = all.where((p) => p.id == parentId).firstOrNull;
  if (parent == null) return 'The subject it sits under no longer exists.';
  if (parent.parentId != null) return '"${parent.title.en}" is itself a sub-subject; choose a top-level subject.';
  if (all.any((x) => x.parentId == c.id)) return 'This subject has sub-subjects, so it stays at the top level.';
  return null;
}
