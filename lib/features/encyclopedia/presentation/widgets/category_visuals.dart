import 'package:material_ui/material_ui.dart';

import '../../domain/entities/category.dart';

IconData iconForCategory(CategoryIcon icon) => switch (icon) {
      CategoryIcon.space => Icons.public,
      CategoryIcon.earth => Icons.terrain,
      CategoryIcon.livingWorld => Icons.eco,
      CategoryIcon.humanBody => Icons.favorite_outline,
      CategoryIcon.history => Icons.account_balance,
      CategoryIcon.science => Icons.science_outlined,
      CategoryIcon.culture => Icons.palette_outlined,
      CategoryIcon.other => Icons.auto_stories_outlined,
    };

/// Visual identity for a category, with a neutral fallback while categories
/// are still loading or the id is unknown.
class CategoryVisual {
  const CategoryVisual(this.color, this.icon);

  factory CategoryVisual.of(Category? category, ColorScheme scheme) =>
      category == null
          ? CategoryVisual(scheme.primary, Icons.auto_stories_outlined)
          : CategoryVisual(
              Color(category.accentColor),
              iconForCategory(category.icon),
            );

  final Color color;
  final IconData icon;
}
