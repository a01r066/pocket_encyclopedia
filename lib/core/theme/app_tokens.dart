import 'package:material_ui/material_ui.dart';

/// Design tokens: the only place raw colours, sizes and durations live.
/// Feature code reads colours from `Theme.of(context).colorScheme` and
/// `context.palette`, sizes from [Space], [Radii] and [Layout].
///
/// Direction: calm editorial pages (ink blue, warm paper, serif headings)
/// with the orange brand kept for the logo, highlights and calls to action
/// aimed at kids. See docs/design-system.md.
abstract final class Tokens {
  // Light -------------------------------------------------------------------
  static const paper = Color(0xFFF8F7F3);
  static const surface = Color(0xFFFFFFFF);
  static const ink = Color(0xFF202B36);

  /// Metadata text. The blueprint's #6B7780 is 4.3:1 on paper; this is 5.2:1.
  static const inkSoft = Color(0xFF5E6A73);
  static const primary = Color(0xFF315C73);
  static const primaryContainer = Color(0xFFD6E5EE);
  static const onPrimaryContainer = Color(0xFF12303F);

  /// Editorial gold: rules, badges and icons only (2.4:1, not for text).
  static const gold = Color(0xFFC59A59);

  /// Gold for text on paper (4.9:1).
  static const goldInk = Color(0xFF8A6526);
  static const border = Color(0xFFE5E6E3);
  static const outline = Color(0xFFC8CCC9);
  static const success = Color(0xFF27845C);
  static const warning = Color(0xFFB7791F);
  static const error = Color(0xFFC74747);

  /// Brand orange from the app icon (#FFB847 → #EE6A1A).
  static const brand = Color(0xFFEE6A1A);
  static const brandLight = Color(0xFFFFB847);

  /// Orange for text and icons on white/paper (4.6:1).
  static const brandInk = Color(0xFFB4561C);
  static const brandContainer = Color(0xFFFFE6D3);
  static const onBrandContainer = Color(0xFF4A1F04);

  // Dark (its own palette, not an inversion) ---------------------------------
  static const darkPaper = Color(0xFF12171C);
  static const darkSurface = Color(0xFF181E24);
  static const darkInk = Color(0xFFE6E9EC);
  static const darkInkSoft = Color(0xFFA7B1B9);
  static const darkPrimary = Color(0xFF8DBBD3);
  static const darkOnPrimary = Color(0xFF0E2A38);
  static const darkPrimaryContainer = Color(0xFF23485B);
  static const darkOnPrimaryContainer = Color(0xFFD6E5EE);
  static const darkGold = Color(0xFFD9B77E);
  static const darkBorder = Color(0xFF2B343C);
  static const darkOutline = Color(0xFF46525C);
  static const darkSuccess = Color(0xFF6CC79A);
  static const darkWarning = Color(0xFFE5B567);
  static const darkError = Color(0xFFF08A8A);
  static const darkBrand = Color(0xFFF5A169);
  static const darkBrandContainer = Color(0xFF5A2A0C);
  static const darkOnBrandContainer = Color(0xFFFFDCC4);
}

/// 4-point spacing scale.
abstract final class Space {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 20.0;
  static const xxl = 24.0;
  static const x3 = 32.0;
  static const x4 = 40.0;
  static const x5 = 48.0;
  static const x6 = 64.0;

  /// Side padding of phone pages.
  static const page = 20.0;
}

abstract final class Radii {
  static const input = 12.0;
  static const card = 16.0;
  static const hero = 20.0;
  static const chip = 20.0;
}

abstract final class Motion {
  static const short = Duration(milliseconds: 150);
  static const medium = Duration(milliseconds: 220);

  /// [duration], or zero when the platform asks for reduced motion.
  static Duration of(BuildContext context, Duration duration) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false ? Duration.zero : duration;
}

/// Responsive layout sizes (phones, tablets, desktop browsers).
abstract final class Layout {
  /// Below this the app uses bottom navigation; above it, a side rail.
  static const railBreakpoint = 840.0;

  /// From here the rail shows labels (a sidebar).
  static const sidebarBreakpoint = 1200.0;
  static const sidebarWidth = 256.0;

  /// From here an article shows its contents beside the text.
  static const articleSideTocBreakpoint = 1100.0;
  static const contentMax = 1440.0;

  /// Comfortable reading measure (about 70 characters per line).
  static const readingColumn = 720.0;

  /// Lists and forms on wide screens.
  static const formColumn = 640.0;
  static const minTouchTarget = 44.0;
}

abstract final class FontFamilies {
  static const serif = 'SourceSerif4';
  static const sans = 'Roboto';
}
