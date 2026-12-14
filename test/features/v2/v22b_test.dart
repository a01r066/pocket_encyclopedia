
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_encyclopedia/features/atlas/domain/equal_earth.dart';
import 'package:pocket_encyclopedia/features/atlas/domain/periods.dart';
import 'package:pocket_encyclopedia/features/atlas/presentation/pages/map_page.dart';
import 'package:pocket_encyclopedia/features/atlas/presentation/pages/timeline_page.dart';
import 'package:pocket_encyclopedia/features/atlas/presentation/providers/atlas_providers.dart';
import 'package:pocket_encyclopedia/features/atlas/presentation/widgets/world_map.dart';
import 'package:flutter/services.dart' show rootBundle;

import 'dart:convert';

import 'package:pocket_encyclopedia/features/encyclopedia/domain/entities/article.dart';
import 'package:pocket_encyclopedia/l10n/l10n.dart';
import 'package:pocket_encyclopedia/shared/providers/firebase_providers.dart';

import '../../helpers/fixtures.dart';

Article a(String id, {ArticleWhen? when, ArticlePlace? place}) => Article(
  id: id,
  title: id,
  categoryId: 'earth',
  summary: 's',
  when: when,
  place: place,
);

void main() {
  group('dates and places', () {
    test('parsing is strict about numbers and ranges', () {
      expect(
        ArticleWhen.fromJson({'start': -2560, 'label': ' About 2560 BCE '})!
            .label,
        'About 2560 BCE',
      );
      expect(ArticleWhen.fromJson({'start': 1969.5}), isNull);
      expect(ArticleWhen.fromJson({'start': 1900, 'end': 1800})!.end, isNull);
      expect(ArticleWhen.fromJson('1969'), isNull);
      expect(ArticlePlace.fromJson({'lat': 29.97, 'lng': 31.13})!.lng, 31.13);
      expect(ArticlePlace.fromJson({'lat': 91, 'lng': 0}), isNull);
      expect(ArticlePlace.fromJson({'lat': '29', 'lng': 31}), isNull);
    });

    test('years read naturally in both eras', () {
      expect(const ArticleWhen(start: -2560).years(bce: 'BCE'), '2560 BCE');
      expect(
        const ArticleWhen(start: -2560, end: -2540).years(bce: 'BCE'),
        '2560–2540 BCE',
      );
      expect(
        const ArticleWhen(start: -27, end: 14).years(bce: 'TCN'),
        '27 TCN–14',
      );
      expect(const ArticleWhen(start: 1969).display(bce: 'BCE'), '1969');
      expect(
        const ArticleWhen(start: 1969, label: 'July 1969').display(bce: 'BCE'),
        'July 1969',
      );
    });

    test('periods cover every year once and group in order', () {
      for (final y in [
        -100000,
        -3001,
        -3000,
        -1,
        1,
        500,
        501,
        1999,
        2000,
        2001,
        3000,
      ]) {
        expect(periods.where((p) => p.contains(y)), hasLength(1), reason: '$y');
      }
      final groups = groupByPeriod([
        a('moon', when: const ArticleWhen(start: 1969)),
        a('pyramid', when: const ArticleWhen(start: -2560)),
        a('rome', when: const ArticleWhen(start: -753)),
        a('undated'),
        a('apollo', when: const ArticleWhen(start: 1969)),
      ]);
      expect(
        [for (final (_, l) in groups) l.map((x) => x.id).toList()],
        [
          ['pyramid'],
          ['rome'],
          ['apollo', 'moon'],
        ],
      );
      String label(Period p) => p.label(
        bce: 'BCE',
        before: (y) => 'Before $y',
        since: (y) => '$y to today',
      );
      expect(label(groups.first.$1), '3000–2001 BCE');
      expect(label(periods.first), 'Before 3000 BCE');
      expect(label(periods.last), '2001 to today');
    });

    test('Equal Earth puts the world in the box, north up', () {
      const size = Size(EqualEarth.aspectRatio * 100, 100);
      final centre = EqualEarth.toCanvas(0, 0, size);
      expect(centre.dx, closeTo(size.width / 2, 1e-6));
      expect(centre.dy, closeTo(50, 1e-6));
      expect(EqualEarth.toCanvas(0, 180, size).dx, closeTo(size.width, 1e-3));
      expect(EqualEarth.toCanvas(90, 0, size).dy, closeTo(0, 1e-3));
      expect(
        EqualEarth.toCanvas(30, 31, size).dy,
        lessThan(50),
        reason: 'north is up',
      );
    });
  });

  testWidgets('the bundled world outline is valid', (tester) async {
    final raw = await tester.runAsync(
      () => rootBundle.loadString('assets/maps/land_110m.json'),
    );
    final rings = (jsonDecode(raw!) as Map<String, dynamic>)['rings'] as List;
    expect(rings.length, greaterThan(100));
    for (final r in rings.cast<List>()) {
      expect(r.length.isEven && r.length >= 6, isTrue);
      for (var i = 0; i < r.length; i += 2) {
        expect(
          (r[i] as num).abs() <= 180 && (r[i + 1] as num).abs() <= 90,
          isTrue,
        );
      }
    }
  });

  group('pages', () {
    Future<void> show(WidgetTester tester, String start) async {
      final db = await seededFirestore();
      final articles = db.collection('articles');
      await articles.doc('volcano').update({
        'when': {'start': 79, 'label': 'AD 79'},
        'place': {'lat': 40.82, 'lng': 14.43, 'label': 'Vesuvius, Italy'},
      });
      await articles.doc('plate').update({
        'when': {'start': -2560},
      });
      await articles.doc('lava-lamp').update({
        'when': {'start': 1963},
        'place': {'lat': 50.72, 'lng': -1.87, 'label': 'Dorset, England'},
      });
      await articles.doc('draft-one').update({
        'when': {'start': 1},
        'place': {'lat': 1, 'lng': 1},
      });
      final prefs = await testPrefs();
      final router = GoRouter(
        initialLocation: start,
        routes: [
          GoRoute(
            path: '/timeline',
            builder: (_, s) =>
                TimelinePage(focusId: s.uri.queryParameters['article']),
          ),
          GoRoute(
            path: '/map',
            builder: (_, s) =>
                MapPage(focusId: s.uri.queryParameters['article']),
          ),
          GoRoute(
            path: '/article/:id',
            builder: (_, s) => Text('article ${s.pathParameters['id']}'),
          ),
        ],
      );
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          retry: (_, _) => null,
          overrides: [
            firestoreProvider.overrideWithValue(db),
            prefsProvider.overrideWithValue(prefs),
            landRingsProvider.overrideWith(
              (ref) async => [
                [-10.0, 50.0, 10.0, 50.0, 10.0, 40.0, -10.0, 40.0],
              ],
            ),
          ],
          child: MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets(
      'timeline: periods in order, subject filter, drafts never shown',
      (tester) async {
        await show(tester, '/timeline');
        expect(find.text('3000–2001 BCE'), findsWidgets);
        expect(find.text('2560 BCE'), findsOneWidget);
        expect(find.text('AD 79'), findsOneWidget);
        expect(find.text('1963'), findsOneWidget);
        expect(find.text('Unfinished draft'), findsNothing);
        final pyramid = tester.getTopLeft(find.text('Tectonic plates')).dy;
        final vesuvius = tester.getTopLeft(find.text('Volcanoes')).dy;
        expect(pyramid, lessThan(vesuvius));
        await tester.tap(find.widgetWithText(ChoiceChip, 'Science'));
        await tester.pumpAndSettle();
        expect(find.text('Volcanoes'), findsNothing);
        expect(find.text('Lava lamps'), findsOneWidget);
        await tester.tap(find.text('Lava lamps'));
        await tester.pumpAndSettle();
        expect(find.text('article lava-lamp'), findsOneWidget);
      },
    );

    testWidgets(
      'map: a focused place shows its card; the list works without the map',
      (tester) async {
        await show(tester, '/map?article=volcano');
        expect(find.byType(WorldMap), findsOneWidget);
        expect(find.text('Vesuvius, Italy'), findsOneWidget);
        expect(
          find.bySemanticsLabel(RegExp('World map with 2 places')),
          findsOneWidget,
        );
        await tester.tap(find.byTooltip('Show as a list'));
        await tester.pumpAndSettle();
        expect(find.text('Dorset, England'), findsOneWidget);
        expect(find.text('Unfinished draft'), findsNothing);
        await tester.tap(find.text('Lava lamps'));
        await tester.pumpAndSettle();
        expect(find.text('article lava-lamp'), findsOneWidget);
      },
    );
  });
}
