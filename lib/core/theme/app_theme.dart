import 'package:material_ui/material_ui.dart';

/// Calm, bookish palette: deep teal ink on warm paper. Category accents bring
/// the colour; the chrome stays quiet so illustrations stand out.
abstract final class AppTheme {
  static const _seed = Color(0xFF1F5F6B);

  static ThemeData light() => _build(
        ColorScheme.fromSeed(
          seedColor: _seed,
          surface: const Color(0xFFFBF8F3),
        ),
      );

  static ThemeData dark() => _build(
        ColorScheme.fromSeed(seedColor: _seed, brightness: Brightness.dark),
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
        ),
      );

  static ThemeData _build(ColorScheme scheme) {
    final base = ThemeData(colorScheme: scheme, useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: base.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHigh,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
      textTheme: base.textTheme.copyWith(
        headlineMedium: base.textTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.w700,
          height: 1.15,
        ),
        bodyLarge: base.textTheme.bodyLarge?.copyWith(height: 1.55),
      ),
    );
  }
}
