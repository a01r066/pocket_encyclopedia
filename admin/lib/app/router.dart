import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/auth/staff.dart';
import '../core/widgets/unsaved_changes.dart';
import '../features/answers/presentation/answer_editor_page.dart';
import '../features/answers/presentation/answers_page.dart';
import '../features/articles/presentation/article_editor_page.dart';
import '../features/articles/presentation/articles_page.dart';
import '../features/auth/presentation/no_access_page.dart';
import '../features/auth/presentation/sign_in_page.dart';
import '../features/categories/presentation/categories_page.dart';
import '../features/dashboard/presentation/dashboard_page.dart';
import '../features/collections/presentation/collection_editor_page.dart';
import '../features/collections/presentation/collections_page.dart';
import '../features/field_guides/presentation/guide_editor_page.dart';
import '../features/field_guides/presentation/guides_page.dart';
import '../features/paths/presentation/path_editor_page.dart';
import '../features/paths/presentation/paths_page.dart';
import '../features/quizzes/presentation/quiz_editor_page.dart';
import '../features/quizzes/presentation/quizzes_page.dart';
import '../features/sources/presentation/sources_page.dart';
import '../features/today/presentation/today_page.dart';
import '../features/media/media_page.dart';
import '../features/operations/operations_pages.dart';
import '../features/users/presentation/users_page.dart';
import 'shell.dart';

abstract final class Paths {
  static const loading = '/loading';
  static const signIn = '/sign-in';
  static const noAccess = '/no-access';
  static const dashboard = '/';
  static const articles = '/articles';
  static const categories = '/categories';
  static const quizzes = '/quizzes';
  static const guides = '/guides';
  static const collections = '/collections';
  static const answers = '/answers';
  static const paths = '/paths';
  static const today = '/today';
  static const sources = '/sources';
  static const users = '/users';
  static const reviewQueue = '/review';
  static const feedback = '/feedback';
  static const homeSections = '/home-sections';
  static const translations = '/translations';
  static const media = '/media';
  static const audit = '/audit';

  static String article(String id) => '/articles/edit/$id';
  static const newArticle = '/articles/new';
  static String quiz(String id) => '/quizzes/edit/$id';
  static const newQuiz = '/quizzes/new';
  static String guide(String id) => '/guides/edit/$id';
  static const newGuide = '/guides/new';
  static String collection(String id) => '/collections/edit/$id';
  static const newCollection = '/collections/new';
  static String answer(String id) => '/answers/edit/$id';
  static const newAnswer = '/answers/new';
  static String path(String id) => '/paths/edit/$id';
  static const newPath = '/paths/new';
}

final _rootKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier(0);
  ref.listen(staffProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  Future<bool> leaveEditor(BuildContext context, GoRouterState _) async {
    if (!ref.read(unsavedChangesProvider)) return true;
    final discard = await confirmDiscard(context);
    if (discard) ref.read(unsavedChangesProvider.notifier).set(false);
    return discard;
  }

  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: Paths.dashboard,
    refreshListenable: refresh,
    redirect: (context, state) {
      final staff = ref.read(staffProvider);
      final loc = state.matchedLocation;
      if (!staff.hasValue && !staff.hasError) {
        return loc == Paths.loading ? null : Paths.loading;
      }
      final s = staff.value;
      if (s == null) return loc == Paths.signIn ? null : Paths.signIn;
      if (!s.isStaff) return loc == Paths.noAccess ? null : Paths.noAccess;
      if (loc == Paths.signIn || loc == Paths.noAccess || loc == Paths.loading) return Paths.dashboard;
      if ((loc.startsWith(Paths.users) || loc.startsWith(Paths.audit)) && !s.isAdmin) return Paths.dashboard;
      return null;
    },
    routes: [
      GoRoute(
        path: Paths.loading,
        builder: (_, _) => const Scaffold(body: Center(child: CircularProgressIndicator())),
      ),
      GoRoute(path: Paths.signIn, builder: (_, _) => const SignInPage()),
      GoRoute(path: Paths.noAccess, builder: (_, _) => const NoAccessPage()),
      ShellRoute(
        builder: (context, state, child) => AdminShell(location: state.matchedLocation, child: child),
        routes: [
          GoRoute(path: Paths.dashboard, builder: (_, _) => const DashboardPage()),
          GoRoute(
            path: Paths.articles,
            builder: (_, _) => const ArticlesPage(),
            routes: [
              GoRoute(
                path: 'new',
                onExit: leaveEditor,
                builder: (_, _) => const ArticleEditorPage(id: null),
              ),
              GoRoute(
                path: 'edit/:id',
                onExit: leaveEditor,
                builder: (_, state) =>
                    ArticleEditorPage(key: ValueKey(state.pathParameters['id']), id: state.pathParameters['id']),
              ),
            ],
          ),
          GoRoute(path: Paths.categories, builder: (_, _) => const CategoriesPage()),
          GoRoute(
            path: Paths.quizzes,
            builder: (_, _) => const QuizzesPage(),
            routes: [
              GoRoute(path: 'new', onExit: leaveEditor, builder: (_, _) => const QuizEditorPage(id: null)),
              GoRoute(
                path: 'edit/:id',
                onExit: leaveEditor,
                builder: (_, state) =>
                    QuizEditorPage(key: ValueKey(state.pathParameters['id']), id: state.pathParameters['id']),
              ),
            ],
          ),
          GoRoute(
            path: Paths.collections,
            builder: (_, _) => const CollectionsPage(),
            routes: [
              GoRoute(path: 'new', onExit: leaveEditor, builder: (_, _) => const CollectionEditorPage(id: null)),
              GoRoute(
                path: 'edit/:id',
                onExit: leaveEditor,
                builder: (_, state) =>
                    CollectionEditorPage(key: ValueKey(state.pathParameters['id']), id: state.pathParameters['id']),
              ),
            ],
          ),
          GoRoute(
            path: Paths.guides,
            builder: (_, _) => const GuidesPage(),
            routes: [
              GoRoute(path: 'new', onExit: leaveEditor, builder: (_, _) => const GuideEditorPage(id: null)),
              GoRoute(
                path: 'edit/:id',
                onExit: leaveEditor,
                builder: (_, state) =>
                    GuideEditorPage(key: ValueKey(state.pathParameters['id']), id: state.pathParameters['id']),
              ),
            ],
          ),
          GoRoute(
            path: Paths.answers,
            builder: (_, _) => const AnswersPage(),
            routes: [
              GoRoute(path: 'new', onExit: leaveEditor, builder: (_, _) => const AnswerEditorPage(id: null)),
              GoRoute(
                path: 'edit/:id',
                onExit: leaveEditor,
                builder: (_, state) =>
                    AnswerEditorPage(key: ValueKey(state.pathParameters['id']), id: state.pathParameters['id']),
              ),
            ],
          ),
          GoRoute(
            path: Paths.paths,
            builder: (_, _) => const PathsPage(),
            routes: [
              GoRoute(path: 'new', onExit: leaveEditor, builder: (_, _) => const PathEditorPage(id: null)),
              GoRoute(
                path: 'edit/:id',
                onExit: leaveEditor,
                builder: (_, state) =>
                    PathEditorPage(key: ValueKey(state.pathParameters['id']), id: state.pathParameters['id']),
              ),
            ],
          ),
          GoRoute(path: Paths.today, builder: (_, _) => const TodayPage()),
          GoRoute(path: Paths.sources, builder: (_, _) => const SourcesPage()),
          GoRoute(path: Paths.users, builder: (_, _) => const UsersPage()),
          GoRoute(path: Paths.reviewQueue, builder: (_, _) => const ReviewQueuePage()),
          GoRoute(path: Paths.feedback, builder: (_, _) => const FeedbackPage()),
          GoRoute(path: Paths.homeSections, builder: (_, _) => const HomeSectionsPage()),
          GoRoute(path: Paths.translations, builder: (_, _) => const TranslationsPage()),
          GoRoute(path: Paths.media, builder: (_, _) => const MediaPage()),
          GoRoute(path: Paths.audit, builder: (_, _) => const AuditPage()),
        ],
      ),
    ],
  );
});
