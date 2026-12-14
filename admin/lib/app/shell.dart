import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/auth/staff.dart';
import '../core/model/display_language.dart';
import 'env.dart';
import 'router.dart';
import 'theme.dart';

class _Destination {
  const _Destination(this.path, this.label, this.icon);
  final String path;
  final String label;
  final IconData icon;
}

class _Group {
  const _Group(this.title, this.items, {this.adminOnly = false});
  final String? title;
  final List<_Destination> items;
  final bool adminOnly;
}

const _groups = [
  _Group(null, [_Destination(Paths.dashboard, 'Dashboard', Icons.insights_outlined)]),
  _Group('Content', [
    _Destination(Paths.articles, 'Articles', Icons.menu_book_outlined),
    _Destination(Paths.categories, 'Categories', Icons.category_outlined),
    _Destination(Paths.quizzes, 'Quizzes', Icons.quiz_outlined),
    _Destination(Paths.paths, 'Learning paths', Icons.route_outlined),
    _Destination(Paths.answers, 'Answers', Icons.tips_and_updates_outlined),
    _Destination(Paths.guides, 'Field guides', Icons.download_for_offline_outlined),
    _Destination(Paths.collections, 'Collections', Icons.collections_bookmark_outlined),
  ]),
  _Group('Publishing', [
    _Destination(Paths.reviewQueue, 'Review queue', Icons.fact_check_outlined),
    _Destination(Paths.homeSections, 'Home sections', Icons.view_quilt_outlined),
    _Destination(Paths.today, 'Today', Icons.calendar_today_outlined),
    _Destination(Paths.translations, 'Translations', Icons.translate_outlined),
    _Destination(Paths.media, 'Media library', Icons.photo_library_outlined),
    _Destination(Paths.feedback, 'Reader feedback', Icons.feedback_outlined),
    _Destination(Paths.sources, 'Sources & packages', Icons.inventory_2_outlined),
  ]),
  _Group('Team', [
    _Destination(Paths.users, 'Users', Icons.manage_accounts_outlined),
    _Destination(Paths.audit, 'Audit log', Icons.history_outlined),
  ], adminOnly: true),
];

/// Sidebar, top bar and environment badge around every staff page.
class AdminShell extends ConsumerWidget {
  const AdminShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wide = MediaQuery.sizeOf(context).width >= 1000;
    final sidebar = _Sidebar(location: location, closeOnTap: !wide);
    return Scaffold(
      drawer: wide ? null : Drawer(backgroundColor: AdminColors.background, child: sidebar),
      body: Row(
        children: [
          if (wide) ...[SizedBox(width: 280, child: sidebar), const VerticalDivider(width: 1)],
          Expanded(
            child: Column(
              children: [
                _TopBar(showMenu: !wide),
                const Divider(height: 1),
                Expanded(child: child),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.showMenu});
  final bool showMenu;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 72,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          if (showMenu)
            Builder(
              builder: (context) => IconButton(
                tooltip: 'Menu',
                onPressed: () => Scaffold.of(context).openDrawer(),
                icon: const Icon(Icons.menu),
              ),
            ),
          const Spacer(),
          const EnvPill(),
        ],
      ),
    ),
  );
}

/// Which Firebase project the portal is using: Live (production), Dev or
/// Emulator.
class EnvPill extends StatelessWidget {
  const EnvPill({super.key});

  @override
  Widget build(BuildContext context) {
    final env = AdminEnv.current;
    final (label, dot) = switch (env) {
      AdminEnv.prod => ('Live', AdminColors.positive),
      AdminEnv.dev => ('Dev', AdminColors.info),
      AdminEnv.emulator => ('Emulator', AdminColors.warning),
    };
    return Tooltip(
      message: env == AdminEnv.prod
          ? 'Production: changes here are live in the app.'
          : 'Not the live app: changes only affect ${env == AdminEnv.dev ? 'the dev project' : 'local emulators'}.',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: AdminColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AdminColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
            ),
            const SizedBox(width: 10),
            Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}

class _Sidebar extends ConsumerWidget {
  const _Sidebar({required this.location, required this.closeOnTap});

  final String location;
  final bool closeOnTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final staff = ref.watch(currentStaffProvider);
    bool selected(_Destination d) => d.path == Paths.dashboard ? location == d.path : location.startsWith(d.path);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 28),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset('assets/logo_mark.png', height: 40),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: 'Pocket Encyclopedia\n',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          TextSpan(
                            text: 'Admin',
                            style: TextStyle(color: AdminColors.textMuted),
                          ),
                        ],
                      ),
                      style: TextStyle(fontSize: 17, height: 1.25),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                children: [
                  for (final g in _groups)
                    if (!g.adminOnly || staff.isAdmin) ...[
                      if (g.title != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                          child: Text(g.title!, style: const TextStyle(fontSize: 14, color: AdminColors.textMuted)),
                        ),
                      for (final d in g.items)
                        _NavItem(
                          destination: d,
                          selected: selected(d),
                          onTap: () {
                            if (closeOnTap) Navigator.of(context).maybePop();
                            context.go(d.path);
                          },
                        ),
                    ],
                ],
              ),
            ),
            const Divider(height: 32),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    staff.displayName?.trim().isNotEmpty == true ? staff.displayName! : (staff.role?.label ?? ''),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    [if (staff.email != null) staff.email!, if (staff.role != null) staff.role!.label].join(' · '),
                    style: const TextStyle(fontSize: 14, color: AdminColors.textMuted),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const _LanguageSwitch(),
                      const Spacer(),
                      IconButton(
                        tooltip: 'Sign out',
                        onPressed: () => FirebaseAuth.instance.signOut(),
                        icon: const Icon(Icons.logout),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.destination, required this.selected, required this.onTap});

  final _Destination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Material(
      color: selected ? AdminColors.card : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: selected ? AdminColors.border : Colors.transparent),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: Row(
            children: [
              Icon(destination.icon, size: 22, color: selected ? AdminColors.text : AdminColors.textMuted),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  destination.label,
                  style: TextStyle(fontSize: 16, fontWeight: selected ? FontWeight.w500 : FontWeight.w400),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// EN / VI: the language titles are shown in across lists and the dashboard.
class _LanguageSwitch extends ConsumerWidget {
  const _LanguageSwitch();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(displayLanguageProvider);
    Widget segment(String code) {
      final on = lang == code;
      return InkWell(
        onTap: () => ref.read(displayLanguageProvider.notifier).set(code),
        child: Container(
          width: 56,
          padding: const EdgeInsets.symmetric(vertical: 9),
          alignment: Alignment.center,
          color: on ? AdminColors.muted : AdminColors.card,
          child: Text(
            code.toUpperCase(),
            style: TextStyle(fontSize: 15, fontWeight: on ? FontWeight.w600 : FontWeight.w400),
          ),
        ),
      );
    }

    return Tooltip(
      message: 'Show titles in English or Vietnamese',
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AdminColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            segment('en'),
            const SizedBox(width: 1, height: 38, child: ColoredBox(color: AdminColors.border)),
            segment('vi'),
          ],
        ),
      ),
    );
  }
}
