import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/encyclopedia/presentation/pages/connections_page.dart';
import '../../features/atlas/presentation/pages/map_page.dart';
import '../../features/atlas/presentation/pages/timeline_page.dart';
import '../../features/about/presentation/pages/about_page.dart';
import '../../features/auth/presentation/pages/account_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/providers/auth_providers.dart';
import '../../features/bookmarks/presentation/pages/bookmarks_page.dart';
import '../../features/collections/presentation/pages/collections_pages.dart';
import '../../features/encyclopedia/presentation/pages/article_page.dart';
import '../../features/encyclopedia/presentation/pages/category_page.dart';
import '../../features/encyclopedia/presentation/pages/discover_page.dart';
import '../../features/encyclopedia/presentation/pages/explore_page.dart';
import '../../features/explore/domain/explore_models.dart';
import '../../features/explore/presentation/pages/explore_section_page.dart';
import '../../features/field_guides/presentation/pages/field_guide_page.dart';
import '../../features/field_guides/presentation/pages/field_guides_page.dart';
import '../../features/paths/presentation/pages/path_page.dart';
import '../../features/pictures/presentation/pages/find_it_page.dart';
import '../../features/pictures/presentation/pages/picture_page.dart';
import '../../features/pictures/presentation/pages/pictures_page.dart';
import '../../features/premium/presentation/pages/premium_page.dart';
import '../../features/profile/domain/profile_sections.dart';
import '../../features/profile/presentation/pages/legal_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/profile/presentation/pages/settings_pages.dart';
import '../../features/premium/presentation/widgets/premium_entry.dart';
import '../../features/profiles/presentation/pages/profiles_page.dart';
import '../../features/progress/presentation/pages/family_report_page.dart';
import '../../features/quizzes/presentation/pages/quiz_play_page.dart';
import '../../features/quizzes/presentation/pages/quizzes_page.dart';
import '../../features/search/presentation/pages/search_page.dart';
import 'route_names.dart';
import 'shell_scaffold.dart';

final _rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final routerProvider = Provider<GoRouter>((ref) {
  // Re-run redirect whenever auth changes.
  final authTick = ValueNotifier<int>(0);
  ref.listen(authStateChangesProvider, (_, _) => authTick.value++);

  final router = GoRouter(
    navigatorKey: _rootKey,
    initialLocation: Routes.discover,
    refreshListenable: authTick,
    redirect: (context, state) {
      final auth = ref.read(authStateChangesProvider);
      // First auth event not in yet: don't bounce deep links to login.
      if (!auth.hasValue) return null;

      final signedIn = auth.value != null;
      final loc = state.matchedLocation;

      if (!signedIn && _requiresAuth(loc)) {
        return Routes.loginFrom(state.uri.toString());
      }
      // Only redirect away from login when a destination was requested;
      // a login pushed over a page pops itself instead (keeps the stack).
      if (signedIn && loc == Routes.login) {
        return _safeReturnPath(state.uri.queryParameters['from']);
      }
      return null;
    },
    routes: [
      // The bare site root (web) lands on Discover.
      GoRoute(path: '/', redirect: (_, _) => Routes.discover),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => ShellScaffold(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.discover,
              builder: (_, _) => const DiscoverPage(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.explore,
              builder: (_, _) => const ExplorePage(),
              routes: [
                GoRoute(
                  path: 'category/:categoryId',
                  builder: (_, state) => CategoryPage(
                    categoryId: state.pathParameters['categoryId']!,
                  ),
                ),
                GoRoute(
                  path: ':section',
                  redirect: (_, state) =>
                      ExploreSection.fromWire(state.pathParameters['section']) == null
                      ? Routes.explore
                      : null,
                  builder: (_, state) => ExploreSectionPage(
                    section: ExploreSection.fromWire(state.pathParameters['section'])!,
                  ),
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.search,
              builder: (_, _) => const SearchPage(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.saved,
              builder: (_, _) => const BookmarksPage(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.profile,
              builder: (_, _) => const ProfilePage(),
            ),
          ]),
        ],
      ),
      // Full-screen pages pushed over the tabs.
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/article/:articleId',
        builder: (_, state) =>
            ArticlePage(articleId: state.pathParameters['articleId']!),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: Routes.quizzes,
        builder: (_, _) => const QuizzesPage(),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: Routes.settings,
        builder: (_, _) => const SettingsPage(),
        routes: [
          GoRoute(
            path: ':page',
            redirect: (_, state) =>
                SettingsSection.fromWire(state.pathParameters['page']) == null
                ? Routes.settings
                : null,
            builder: (_, state) => SettingsSectionPage(
              section: SettingsSection.fromWire(state.pathParameters['page'])!,
            ),
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/legal/:page',
        redirect: (_, state) =>
            LegalPage.fromWire(state.pathParameters['page']) == null ? Routes.profile : null,
        builder: (_, state) =>
            LegalDocumentPage(page: LegalPage.fromWire(state.pathParameters['page'])!),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/quiz/:quizId',
        builder: (_, state) =>
            QuizPlayPage(quizId: state.pathParameters['quizId']!),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: Routes.login,
        builder: (_, state) =>
            LoginPage(from: state.uri.queryParameters['from']),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: Routes.account,
        builder: (_, _) => const AccountPage(),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: Routes.about,
        builder: (_, _) => const AboutPage(),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: Routes.profiles,
        builder: (_, _) => const ProfilesPage(),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: Routes.familyReport,
        builder: (_, _) => const FamilyReportPage(),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/connections/:articleId',
        builder: (_, state) => ConnectionsPage(articleId: state.pathParameters['articleId']!),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: Routes.timeline,
        builder: (_, state) => TimelinePage(focusId: state.uri.queryParameters['article']),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: Routes.map,
        builder: (_, state) => MapPage(focusId: state.uri.queryParameters['article']),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: Routes.pictures,
        builder: (_, _) => const PicturesPage(),
        routes: [
          GoRoute(
            path: ':articleId',
            builder: (_, state) => PicturePage(articleId: state.pathParameters['articleId']!),
            routes: [
              GoRoute(
                path: 'find',
                builder: (_, state) => FindItPage(articleId: state.pathParameters['articleId']!),
              ),
            ],
          ),
        ],
      ),
      // Web reader only (shareable link for the family plan); the apps
      // never offer it, so it falls back to Discover there.
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: Routes.family,
        redirect: (_, _) => kIsWeb ? null : Routes.discover,
        builder: (_, _) => const PremiumPage(),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: Routes.premium,
        builder: (_, state) => PremiumPage(
          reason: PremiumReason.fromWire(state.uri.queryParameters['reason']),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: '/paths/:pathId',
        builder: (_, state) => PathPage(pathId: state.pathParameters['pathId']!),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: Routes.collections,
        builder: (_, _) => const CollectionsPage(),
        routes: [
          GoRoute(
            path: ':collectionId',
            builder: (_, state) =>
                CollectionPage(collectionId: state.pathParameters['collectionId']!),
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: Routes.fieldGuides,
        builder: (_, _) => const FieldGuidesPage(),
        routes: [
          GoRoute(
            path: ':guideId',
            builder: (_, state) =>
                FieldGuidePage(guideId: state.pathParameters['guideId']!),
          ),
        ],
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    authTick.dispose();
  });
  return router;
});

/// Browsing, search, quizzes and the Saved tab (which shows its own prompt)
/// are open to guests — store reviewers and kids can explore without an
/// account. Only account pages require sign-in.
bool _requiresAuth(String location) => location.startsWith(Routes.account);

/// Accept only in-app paths, never another host or a login loop.
String? _safeReturnPath(String? from) {
  if (from == null || !from.startsWith('/') || from.startsWith('//')) {
    return null;
  }
  if (from.startsWith(Routes.login)) return null;
  return from;
}
