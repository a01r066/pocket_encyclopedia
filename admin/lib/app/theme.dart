import 'package:material_ui/material_ui.dart';

/// The portal's palette: warm paper background, white cards, terracotta for
/// the main action, green for good news.
abstract final class AdminColors {
  static const background = Color(0xFFF7F6F3);
  static const card = Color(0xFFFFFFFF);
  static const muted = Color(0xFFF3F1ED);
  static const border = Color(0xFFE6E2DB);
  static const borderStrong = Color(0xFF2A2825);
  static const text = Color(0xFF1D1C1A);
  static const textMuted = Color(0xFF6E6A63);
  static const textFaint = Color(0xFF8E8A82);
  static const primary = Color(0xFFC4502E);
  static const primarySoft = Color(0xFFF8E6DE);
  static const positive = Color(0xFF2F7A4D);
  static const positiveSoft = Color(0xFFE4F1E7);
  static const warning = Color(0xFF8A5A00);
  static const warningSoft = Color(0xFFFBF0D9);
  static const info = Color(0xFF3355D1);
  static const infoSoft = Color(0xFFE6ECFB);
  static const danger = Color(0xFFB3261E);
}

const serif = 'SourceSerif4';

ThemeData buildAdminTheme() {
  final scheme = const ColorScheme.light(
    primary: AdminColors.primary,
    onPrimary: Colors.white,
    primaryContainer: AdminColors.primarySoft,
    onPrimaryContainer: Color(0xFF5C1F0C),
    secondary: AdminColors.text,
    onSecondary: Colors.white,
    secondaryContainer: AdminColors.muted,
    onSecondaryContainer: AdminColors.text,
    tertiary: AdminColors.warning,
    error: AdminColors.danger,
    surface: AdminColors.card,
    onSurface: AdminColors.text,
    onSurfaceVariant: AdminColors.textMuted,
    outline: Color(0xFFCFCAC1),
    outlineVariant: AdminColors.border,
    surfaceContainerLowest: AdminColors.card,
    surfaceContainerLow: Color(0xFFFBFAF8),
    surfaceContainer: AdminColors.background,
    surfaceContainerHigh: AdminColors.muted,
    surfaceContainerHighest: Color(0xFFEAE6E0),
  );
  final radius12 = BorderRadius.circular(12);
  OutlineInputBorder field(Color color, [double width = 1]) => OutlineInputBorder(
    borderRadius: radius12,
    borderSide: BorderSide(color: color, width: width),
  );
  const buttonText = TextStyle(fontSize: 15, fontWeight: FontWeight.w500, fontFamily: 'Roboto');
  const buttonPadding = EdgeInsets.symmetric(horizontal: 20, vertical: 16);
  final base = ThemeData(useMaterial3: true, colorScheme: scheme, fontFamily: 'Roboto');

  return base.copyWith(
    scaffoldBackgroundColor: AdminColors.background,
    visualDensity: VisualDensity.standard,
    textTheme: base.textTheme.copyWith(
      displaySmall: const TextStyle(
        fontFamily: serif,
        fontSize: 36,
        fontWeight: FontWeight.w400,
        color: AdminColors.text,
      ),
      headlineMedium: const TextStyle(
        fontFamily: serif,
        fontSize: 30,
        fontWeight: FontWeight.w400,
        color: AdminColors.text,
      ),
      headlineSmall: const TextStyle(
        fontFamily: serif,
        fontSize: 26,
        fontWeight: FontWeight.w400,
        color: AdminColors.text,
      ),
      titleLarge: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AdminColors.text),
      titleMedium: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AdminColors.text),
      titleSmall: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AdminColors.text),
      bodyLarge: const TextStyle(fontSize: 16, color: AdminColors.text),
      bodyMedium: const TextStyle(fontSize: 15, color: AdminColors.text),
      bodySmall: const TextStyle(fontSize: 13, color: AdminColors.textMuted),
      labelLarge: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: AdminColors.text),
      labelMedium: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AdminColors.textMuted),
    ),
    cardTheme: CardThemeData(
      color: AdminColors.card,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AdminColors.border),
      ),
    ),
    dividerTheme: const DividerThemeData(color: AdminColors.border, thickness: 1, space: 1),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AdminColors.card,
      hoverColor: const Color(0xFFFBFAF8),
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: field(AdminColors.border),
      enabledBorder: field(AdminColors.border),
      focusedBorder: field(AdminColors.borderStrong, 1.5),
      errorBorder: field(AdminColors.danger),
      focusedErrorBorder: field(AdminColors.danger, 1.5),
      disabledBorder: field(AdminColors.border),
      labelStyle: const TextStyle(color: AdminColors.textMuted),
      floatingLabelStyle: const TextStyle(color: AdminColors.text),
      helperStyle: const TextStyle(color: AdminColors.textFaint, fontSize: 12),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AdminColors.primary,
        foregroundColor: Colors.white,
        disabledBackgroundColor: AdminColors.border,
        padding: buttonPadding,
        textStyle: buttonText,
        shape: RoundedRectangleBorder(borderRadius: radius12),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: AdminColors.card,
        foregroundColor: AdminColors.text,
        side: const BorderSide(color: AdminColors.border),
        padding: buttonPadding,
        textStyle: buttonText,
        shape: RoundedRectangleBorder(borderRadius: radius12),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AdminColors.primary,
        textStyle: buttonText,
        shape: RoundedRectangleBorder(borderRadius: radius12),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(style: IconButton.styleFrom(foregroundColor: AdminColors.text)),
    chipTheme: ChipThemeData(
      backgroundColor: AdminColors.card,
      side: const BorderSide(color: AdminColors.border),
      shape: const StadiumBorder(),
      labelStyle: const TextStyle(fontSize: 13, color: AdminColors.text),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AdminColors.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      titleTextStyle: const TextStyle(fontFamily: serif, fontSize: 26, color: AdminColors.text),
    ),
    menuTheme: MenuThemeData(
      style: MenuStyle(
        backgroundColor: const WidgetStatePropertyAll(AdminColors.card),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: radius12,
            side: const BorderSide(color: AdminColors.border),
          ),
        ),
        elevation: const WidgetStatePropertyAll(4),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: AdminColors.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: radius12,
        side: const BorderSide(color: AdminColors.border),
      ),
    ),
    listTileTheme: const ListTileThemeData(
      titleTextStyle: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: AdminColors.text,
        fontFamily: 'Roboto',
      ),
      subtitleTextStyle: TextStyle(fontSize: 13, color: AdminColors.textMuted, fontFamily: 'Roboto'),
      contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 4),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AdminColors.text,
      shape: RoundedRectangleBorder(borderRadius: radius12),
      width: 520,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AdminColors.primary,
      linearTrackColor: AdminColors.muted,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(color: AdminColors.text, borderRadius: BorderRadius.circular(8)),
    ),
  );
}
