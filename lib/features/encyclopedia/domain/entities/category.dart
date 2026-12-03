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
  }) = _Category;
}
