import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../theme/app_palette.dart';
import '../theme/app_tokens.dart';
import '../widgets/app_logo.dart';
import '../widgets/responsive.dart';

/// One tab of the main navigation.
class _Tab {
  const _Tab(this.icon, this.selectedIcon, this.label);
  final IconData icon;
  final IconData selectedIcon;
  final String Function(AppLocalizations) label;
}

final _tabs = [
  _Tab(Icons.auto_awesome_outlined, Icons.auto_awesome, (l) => l.tabDiscover),
  _Tab(Icons.explore_outlined, Icons.explore, (l) => l.tabExplore),
  _Tab(Icons.search, Icons.search, (l) => l.tabSearch),
  _Tab(Icons.bookmark_border, Icons.bookmark, (l) => l.tabSaved),
  _Tab(Icons.person_outline, Icons.person, (l) => l.tabProfile),
];

/// Discover · Explore · Search · Saved · Profile. Bottom navigation on
/// phones; a side rail on tablets and a labelled sidebar in wide browsers.
/// Articles open over the tabs and are not a tab themselves.
class ShellScaffold extends StatelessWidget {
  const ShellScaffold({super.key, required this.shell});

  final StatefulNavigationShell shell;

  // Tapping the current tab again returns to that tab's root.
  void _select(int i) => shell.goBranch(i, initialLocation: i == shell.currentIndex);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (!context.useRail) {
      return Scaffold(
        body: shell,
        bottomNavigationBar: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: _select,
          destinations: [
            for (final t in _tabs)
              NavigationDestination(
                icon: Icon(t.icon),
                selectedIcon: Icon(t.selectedIcon),
                label: t.label(l10n),
              ),
          ],
        ),
      );
    }
    final extended = context.useSidebar;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            extended: extended,
            minExtendedWidth: Layout.sidebarWidth,
            selectedIndex: shell.currentIndex,
            onDestinationSelected: _select,
            labelType: extended ? NavigationRailLabelType.none : NavigationRailLabelType.all,
            leading: Padding(
              padding: const EdgeInsets.fromLTRB(Space.sm, Space.lg, Space.sm, Space.xxl),
              child: extended
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const AppLogo(height: 30),
                        const SizedBox(width: Space.md),
                        Text(
                          l10n.appTitle,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontFamily: FontFamilies.serif,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    )
                  : const AppLogo(height: 30),
            ),
            destinations: [
              for (final t in _tabs)
                NavigationRailDestination(
                  icon: Icon(t.icon),
                  selectedIcon: Icon(t.selectedIcon),
                  label: Text(t.label(l10n)),
                ),
            ],
          ),
          VerticalDivider(width: 1, color: context.palette.border),
          Expanded(
            child: ColoredBox(color: scheme.surface, child: shell),
          ),
        ],
      ),
    );
  }
}
