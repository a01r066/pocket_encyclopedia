import 'package:material_ui/material_ui.dart';

import 'app_palette.dart';
import 'app_tokens.dart';

/// Editorial reading theme: ink-blue actions and serif headings on warm
/// paper, white cards with hairline borders instead of shadows. Category
/// colours and the orange brand bring the colour; the chrome stays quiet so
/// illustrations stand out. All values come from [Tokens].
abstract final class AppTheme {
  static ThemeData light() => _build(
    ColorScheme.fromSeed(seedColor: Tokens.primary).copyWith(
      primary: Tokens.primary,
      onPrimary: Colors.white,
      primaryContainer: Tokens.primaryContainer,
      onPrimaryContainer: Tokens.onPrimaryContainer,
      secondary: Tokens.goldInk,
      onSecondary: Colors.white,
      secondaryContainer: const Color(0xFFF3E7D3),
      onSecondaryContainer: const Color(0xFF3D2A0B),
      tertiary: Tokens.brandInk,
      onTertiary: Colors.white,
      tertiaryContainer: Tokens.brandContainer,
      onTertiaryContainer: Tokens.onBrandContainer,
      error: Tokens.error,
      surface: Tokens.paper,
      onSurface: Tokens.ink,
      onSurfaceVariant: Tokens.inkSoft,
      surfaceContainerLowest: Tokens.surface,
      surfaceContainerLow: const Color(0xFFF2F1EC),
      surfaceContainer: const Color(0xFFEDECE7),
      surfaceContainerHigh: const Color(0xFFE8E7E2),
      surfaceContainerHighest: const Color(0xFFE2E1DC),
      outline: Tokens.outline,
      outlineVariant: Tokens.border,
    ),
    AppPalette.light,
  );

  static ThemeData dark() => _build(
    ColorScheme.fromSeed(
      seedColor: Tokens.primary,
      brightness: Brightness.dark,
    ).copyWith(
      primary: Tokens.darkPrimary,
      onPrimary: Tokens.darkOnPrimary,
      primaryContainer: Tokens.darkPrimaryContainer,
      onPrimaryContainer: Tokens.darkOnPrimaryContainer,
      secondary: Tokens.darkGold,
      onSecondary: const Color(0xFF2E2108),
      secondaryContainer: const Color(0xFF4A3816),
      onSecondaryContainer: const Color(0xFFF3E7D3),
      tertiary: Tokens.darkBrand,
      onTertiary: const Color(0xFF3A1804),
      tertiaryContainer: Tokens.darkBrandContainer,
      onTertiaryContainer: Tokens.darkOnBrandContainer,
      error: Tokens.darkError,
      surface: Tokens.darkPaper,
      onSurface: Tokens.darkInk,
      onSurfaceVariant: Tokens.darkInkSoft,
      surfaceContainerLowest: const Color(0xFF0E1216),
      surfaceContainerLow: Tokens.darkSurface,
      surfaceContainer: const Color(0xFF1C232A),
      surfaceContainerHigh: const Color(0xFF222A32),
      surfaceContainerHighest: const Color(0xFF28313A),
      outline: Tokens.darkOutline,
      outlineVariant: Tokens.darkBorder,
    ),
    AppPalette.dark,
  );

  /// Warm paper for long reading: brown ink on cream. Body text on the
  /// background is about 11:1 contrast (WCAG AAA).
  static ThemeData sepia() => _build(
    ColorScheme.fromSeed(
      seedColor: const Color(0xFF8A5A2B),
      surface: const Color(0xFFF4ECD8),
    ).copyWith(
      onSurface: const Color(0xFF3B2A1A),
      onSurfaceVariant: const Color(0xFF5F4B37),
      surfaceContainerLowest: const Color(0xFFFAF4E6),
      surfaceContainerLow: const Color(0xFFEFE5CD),
      surfaceContainer: const Color(0xFFEADFC4),
      surfaceContainerHigh: const Color(0xFFE5D8BB),
      surfaceContainerHighest: const Color(0xFFDFD0B1),
      outlineVariant: const Color(0xFFDCCFB3),
    ),
    AppPalette.sepia,
  );

  /// Cards sit on the page as white (or raised dark) panels.
  static Color cardColor(ColorScheme s) => s.brightness == Brightness.dark
      ? s.surfaceContainerLow
      : s.surfaceContainerLowest;

  static ThemeData _build(ColorScheme scheme, AppPalette palette) {
    final base = ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      fontFamily: FontFamilies.sans,
    );
    final t = base.textTheme;
    TextStyle? serif(TextStyle? s, {double? height, FontWeight w = FontWeight.w600}) =>
        s?.copyWith(
          fontFamily: FontFamilies.serif,
          fontWeight: w,
          height: height,
          letterSpacing: 0,
          color: scheme.onSurface,
        );
    final text = t.copyWith(
      displaySmall: serif(t.displaySmall, height: 1.12),
      headlineLarge: serif(t.headlineLarge, height: 1.15),
      headlineMedium: serif(t.headlineMedium, height: 1.18),
      headlineSmall: serif(t.headlineSmall, height: 1.22),
      titleLarge: serif(t.titleLarge, height: 1.25),
      titleMedium: t.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      bodyLarge: t.bodyLarge?.copyWith(height: 1.6),
      bodyMedium: t.bodyMedium?.copyWith(height: 1.5),
      labelLarge: t.labelLarge?.copyWith(fontWeight: FontWeight.w600),
    );
    final hairline = BorderSide(color: scheme.outlineVariant);
    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      textTheme: text,
      extensions: [palette],
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1, thickness: 1),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        centerTitle: false,
        shape: Border(bottom: BorderSide(color: Colors.transparent)),
        titleTextStyle: text.titleLarge,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: cardColor(scheme),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.card),
          side: hairline,
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.chip),
          side: hairline,
        ),
      ),
      listTileTheme: const ListTileThemeData(
        minVerticalPadding: 10,
        contentPadding: EdgeInsets.symmetric(horizontal: Space.lg),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardColor(scheme),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Radii.input),
          borderSide: hairline,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Radii.input),
          borderSide: hairline,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Radii.input),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cardColor(scheme),
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primaryContainer,
        height: 68,
        labelTextStyle: WidgetStatePropertyAll(
          text.labelMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: cardColor(scheme),
        indicatorColor: scheme.primaryContainer,
        selectedLabelTextStyle: text.labelLarge?.copyWith(color: scheme.onSurface),
        unselectedLabelTextStyle: text.labelLarge?.copyWith(color: scheme.onSurfaceVariant),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          side: WidgetStatePropertyAll(BorderSide(color: scheme.outline)),
        ),
      ),
    );
  }
}
