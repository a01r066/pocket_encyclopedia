import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';

/// Screen classes used for layout decisions (not device detection).
extension ResponsiveX on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;

  /// Side rail instead of bottom navigation (tablets, desktop browsers).
  bool get useRail => screenWidth >= Layout.railBreakpoint;

  /// Labelled sidebar instead of an icon rail.
  bool get useSidebar => screenWidth >= Layout.sidebarBreakpoint;
}

/// Centres [child] in a column at most [maxWidth] wide, with page padding.
/// Phones get the usual side padding; wide screens get a calm measure.
class PageBody extends StatelessWidget {
  const PageBody({
    super.key,
    required this.child,
    this.maxWidth = Layout.contentMax,
    this.padding = const EdgeInsets.symmetric(horizontal: Space.page),
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Padding(padding: padding, child: child),
    ),
  );
}

/// Sliver version of [PageBody]: horizontal padding that grows on wide
/// screens so content stays within [maxWidth].
class SliverPageBody extends StatelessWidget {
  const SliverPageBody({
    super.key,
    required this.sliver,
    this.maxWidth = Layout.contentMax,
    this.vertical = EdgeInsets.zero,
  });

  final Widget sliver;
  final double maxWidth;
  final EdgeInsets vertical;

  @override
  Widget build(BuildContext context) => SliverLayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.crossAxisExtent;
      final side = width > maxWidth + 2 * Space.page
          ? (width - maxWidth) / 2
          : Space.page;
      return SliverPadding(
        padding: EdgeInsets.fromLTRB(side, vertical.top, side, vertical.bottom),
        sliver: sliver,
      );
    },
  );
}
