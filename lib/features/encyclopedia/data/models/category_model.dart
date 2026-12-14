import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/category.dart';

part 'category_model.freezed.dart';
part 'category_model.g.dart';

@freezed
abstract class CategoryModel with _$CategoryModel {
  const CategoryModel._();

  const factory CategoryModel({
    required String id,
    required String title,
    @Default('') String description,
    @Default('other') String icon,
    /// Hex string like "#1F6F8B" — readable in the console and seed files.
    @Default('#3D6B7D') String accent,
    @Default(0) int order,
    String? parentId,
  }) = _CategoryModel;

  factory CategoryModel.fromJson(Map<String, dynamic> json) =>
      _$CategoryModelFromJson(json);

  Category toEntity() => Category(
        id: id,
        title: title,
        description: description,
        icon: CategoryIcon.fromWire(icon),
        accentColor: parseHexColor(accent),
        order: order,
        parentId: parentId == null || parentId!.isEmpty ? null : parentId,
      );
}

/// "#RRGGBB" or "#AARRGGBB" → ARGB int. Falls back to a neutral slate.
int parseHexColor(String hex) {
  var value = hex.replaceFirst('#', '');
  if (value.length == 6) value = 'FF$value';
  return int.tryParse(value, radix: 16) ?? 0xFF3D6B7D;
}
