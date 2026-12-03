import 'package:material_ui/material_ui.dart';

/// The Pocket Encyclopedia logo mark (encyclopedia volumes and a lens over
/// the world). Generated from assets/branding/source/logo_mark.svg by
/// tool/branding/generate_icons.py; 2.0x and 3.0x variants are picked
/// automatically for the screen density.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.height = 48, this.semanticLabel});

  static const asset = 'assets/branding/logo_mark.png';

  /// The mark is slightly wider than tall (about 6:5).
  final double height;

  /// Null makes the logo decorative (hidden from screen readers), which is
  /// right when the app name is already written next to it.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => Image.asset(
        asset,
        height: height,
        fit: BoxFit.contain,
        semanticLabel: semanticLabel,
        excludeFromSemantics: semanticLabel == null,
        filterQuality: FilterQuality.medium,
      );
}
