import 'package:freezed_annotation/freezed_annotation.dart';

part 'category.freezed.dart';

/// Icon key stored in Firestore. Wire values are explicit so renaming a Dart
/// identifier never breaks stored data.
enum CategoryIcon {
  space('space'),
  earth('earth'),
  livingWorld('living_world'),
  humanBody('human_body'),
  history('history'),
  science('science'),
  culture('culture'),
  other('other');

  const CategoryIcon(this.wire);
  final String wire;

  static CategoryIcon fromWire(String? value) => CategoryIcon.values
      .firstWhere((e) => e.wire == value, orElse: () => CategoryIcon.other);
}

@freezed
abstract class Category with _$Category {
  const factory Category({
    required String id,
    required String title,
    required String description,
    required CategoryIcon icon,
    /// ARGB, e.g. 0xFF1F6F8B.
    required int accentColor,
    required int order,

    /// The subject this one sits under (one level only); null for a
    /// top-level subject.
    String? parentId,
  }) = _Category;
}

extension CategoryTree on List<Category> {
  /// Top-level subjects. A subject whose parent is missing (unpublished
  /// or deleted) is shown at the top rather than lost.
  List<Category> get topLevel {
    final ids = {for (final c in this) c.id};
    return [for (final c in this) if (c.parentId == null || !ids.contains(c.parentId)) c];
  }

  List<Category> childrenOf(String id) => [for (final c in this) if (c.parentId == id && c.id != id) c];

  /// [id] and its sub-subjects: what a subject page lists.
  List<String> familyOf(String id) => [id, for (final c in childrenOf(id)) c.id];

  /// The top-level subject [id] belongs to ([id] itself when top-level).
  String rootOf(String id) {
    for (final c in this) {
      if (c.id == id) return c.parentId != null && any((p) => p.id == c.parentId) ? c.parentId! : id;
    }
    return id;
  }
}
