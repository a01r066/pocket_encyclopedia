import 'package:material_ui/material_ui.dart';

import 'app_tokens.dart';

/// Colours the Material [ColorScheme] has no slot for: the orange brand,
/// the editorial gold and status colours. Read with `context.palette`.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.brand,
    required this.brandInk,
    required this.brandContainer,
    required this.onBrandContainer,
    required this.gold,
    required this.goldInk,
    required this.border,
    required this.success,
    required this.warning,
  });

  /// Brand orange for fills (logo, highlights, kid-facing calls to action).
  final Color brand;

  /// Brand orange that is readable as text or icon on the page background.
  final Color brandInk;
  final Color brandContainer;
  final Color onBrandContainer;

  /// Editorial gold for rules and badges.
  final Color gold;

  /// Gold that is readable as text.
  final Color goldInk;

  /// Hairline borders and dividers.
  final Color border;
  final Color success;
  final Color warning;

  static const light = AppPalette(
    brand: Tokens.brand,
    brandInk: Tokens.brandInk,
    brandContainer: Tokens.brandContainer,
    onBrandContainer: Tokens.onBrandContainer,
    gold: Tokens.gold,
    goldInk: Tokens.goldInk,
    border: Tokens.border,
    success: Tokens.success,
    warning: Tokens.warning,
  );

  static const dark = AppPalette(
    brand: Tokens.darkBrand,
    brandInk: Tokens.darkBrand,
    brandContainer: Tokens.darkBrandContainer,
    onBrandContainer: Tokens.darkOnBrandContainer,
    gold: Tokens.darkGold,
    goldInk: Tokens.darkGold,
    border: Tokens.darkBorder,
    success: Tokens.darkSuccess,
    warning: Tokens.darkWarning,
  );

  static const sepia = AppPalette(
    brand: Tokens.brand,
    brandInk: Color(0xFF9A4515),
    brandContainer: Color(0xFFF6D9BF),
    onBrandContainer: Tokens.onBrandContainer,
    gold: Color(0xFFB8893F),
    goldInk: Color(0xFF7A5520),
    border: Color(0xFFDCCFB3),
    success: Color(0xFF2B7550),
    warning: Color(0xFF9A6516),
  );

  @override
  AppPalette copyWith({
    Color? brand,
    Color? brandInk,
    Color? brandContainer,
    Color? onBrandContainer,
    Color? gold,
    Color? goldInk,
    Color? border,
    Color? success,
    Color? warning,
  }) => AppPalette(
    brand: brand ?? this.brand,
    brandInk: brandInk ?? this.brandInk,
    brandContainer: brandContainer ?? this.brandContainer,
    onBrandContainer: onBrandContainer ?? this.onBrandContainer,
    gold: gold ?? this.gold,
    goldInk: goldInk ?? this.goldInk,
    border: border ?? this.border,
    success: success ?? this.success,
    warning: warning ?? this.warning,
  );

  @override
  AppPalette lerp(AppPalette? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      brand: l(brand, other.brand),
      brandInk: l(brandInk, other.brandInk),
      brandContainer: l(brandContainer, other.brandContainer),
      onBrandContainer: l(onBrandContainer, other.onBrandContainer),
      gold: l(gold, other.gold),
      goldInk: l(goldInk, other.goldInk),
      border: l(border, other.border),
      success: l(success, other.success),
      warning: l(warning, other.warning),
    );
  }
}

extension AppPaletteX on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}
