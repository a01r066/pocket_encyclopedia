import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_encyclopedia/features/auth/presentation/providers/auth_providers.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/domain/entities/category.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/presentation/pages/category_page.dart';
import 'package:pocket_encyclopedia/features/search/presentation/pages/search_page.dart';
import 'package:pocket_encyclopedia/l10n/l10n.dart';
import 'package:pocket_encyclopedia/shared/providers/firebase_providers.dart';

import '../../helpers/fixtures.dart';

Category cat(String id, {String? parent}) =>
    Category(id: id, title: id, description: '', icon: CategoryIcon.other, accentColor: 0xFF000000, order: 0, parentId: parent);

void main() {
  group('subject tree', () {
    final all = [cat('earth'), cat('forces', parent: 'earth'), cat('weather', parent: 'earth'), cat('orphan', parent: 'gone'), cat('science')];

    test('top level keeps orphans; families and roots', () {
      expect(all.topLevel.map((c) => c.id), ['earth', 'orphan', 'science']);
      expect(all.familyOf('earth'), ['earth', 'forces', 'weather']);
      expect(all.familyOf('forces'), ['forces']);
      expect(all.rootOf('weather'), 'earth');
      expect(all.rootOf('orphan'), 'orphan');
      expect(all.rootOf('unknown'), 'unknown');
    });
  });

  group('subject pages', () {
    Future<void> show(WidgetTester tester, String start) async {
      final db = await seededFirestore();
      await db.collection('categories').doc('earth-forces').set(
          {'title': 'Volcanoes and earthquakes', 'description': '', 'icon': 'earth', 'accent': '#B5532E', 'order': 21, 'parentId': 'earth'});
      await db.collection('articles').doc('volcano').update({'categoryId': 'earth-forces'});
      final prefs = await testPrefs();
      final router = GoRouter(
        initialLocation: start,
        routes: [
          GoRoute(path: '/explore/category/:id', builder: (_, s) => CategoryPage(categoryId: s.pathParameters['id']!)),
          GoRoute(path: '/article/:id', builder: (_, s) => Text('article ${s.pathParameters['id']}')),
        ],
      );
      await tester.pumpWidget(ProviderScope(
        retry: (_, _) => null,
        overrides: [firestoreProvider.overrideWithValue(db), prefsProvider.overrideWithValue(prefs)],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ));
      await tester.pumpAndSettle();
    }

    testWidgets('a subject lists its sub-subjects and their articles', (tester) async {
      await show(tester, '/explore/category/earth');
      expect(find.widgetWithText(ActionChip, 'Volcanoes and earthquakes'), findsOneWidget);
      expect(find.text('Volcanoes'), findsOneWidget, reason: 'article in the sub-subject');
      expect(find.text('Tectonic plates'), findsOneWidget);
      await tester.tap(find.text('Volcanoes and earthquakes'));
      await tester.pumpAndSettle();
      expect(find.text('Part of Earth'), findsOneWidget);
      expect(find.text('Tectonic plates'), findsNothing);
      expect(find.text('Volcanoes'), findsOneWidget);
      await tester.tap(find.text('Part of Earth'));
      await tester.pumpAndSettle();
      expect(find.text('Tectonic plates'), findsOneWidget);
    });
  });

  testWidgets('search filters by top-level subject and shows 20 results at a time', (tester) async {
    final db = await seededFirestore();
    for (var i = 0; i < 25; i++) {
      await db.collection('articles').doc('rock-$i').set(articleDoc(
            title: 'Rock ${i.toString().padLeft(2, '0')}',
            categoryId: i.isEven ? 'earth-forces' : 'earth',
            searchTerms: ['rock'],
          ));
    }
    await db.collection('categories').doc('earth-forces').set(
        {'title': 'Volcanoes and earthquakes', 'description': '', 'icon': 'earth', 'accent': '#B5532E', 'order': 21, 'parentId': 'earth'});
    final prefs = await testPrefs();
    tester.view.physicalSize = const Size(1200, 8000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(testApp(
      const SearchPage(),
      overrides: [
        firestoreProvider.overrideWithValue(db),
        prefsProvider.overrideWithValue(prefs),
        currentUserProvider.overrideWithValue(null),
      ],
    ));
    await tester.enterText(find.byType(TextField), 'rock');
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.textContaining(RegExp(r'^Rock \d\d$')), findsNWidgets(20));
    expect(find.text('All subjects'), findsNothing, reason: 'sub-subjects count for Earth, so one subject');
    await tester.tap(find.text('Show more (5 more)'));
    await tester.pumpAndSettle();
    expect(find.textContaining(RegExp(r'^Rock \d\d$')), findsNWidgets(25));
    expect(find.textContaining('Show more'), findsNothing);
  });
}
