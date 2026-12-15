import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_encyclopedia/core/clock/clock.dart';
import 'package:pocket_encyclopedia/core/storage/prefs_service.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/domain/entities/article.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/presentation/pages/article_page.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/presentation/widgets/second_language_text.dart';
import 'package:pocket_encyclopedia/features/pictures/domain/find_it_game.dart';
import 'package:pocket_encyclopedia/features/pictures/presentation/pages/find_it_page.dart';
import 'package:pocket_encyclopedia/features/pictures/presentation/pages/pictures_page.dart';
import 'package:pocket_encyclopedia/features/progress/domain/reader_activity.dart';
import 'package:pocket_encyclopedia/features/progress/presentation/pages/family_report_page.dart';
import 'package:pocket_encyclopedia/features/progress/presentation/providers/activity_providers.dart';
import 'package:pocket_encyclopedia/shared/providers/firebase_providers.dart';

import '../helpers/fixtures.dart';
import '../helpers/premium_fakes.dart';

const labels = [
  ImageLabel(text: 'Crater', x: 0.5, y: 0.1),
  ImageLabel(text: 'Magma chamber', x: 0.5, y: 0.9),
  ImageLabel(text: 'Ash cloud', x: 0.15, y: 0.2),
];

void main() {
  group('find it', () {
    test('a close tap finds it; misses are marked, then the spot is hinted', () {
      var g = FindItGame.start(labels, random: Random(3));
      expect(g.targets, hasLength(3));
      final first = g.current!;
      g = g.tap(Offset(first.x + 0.05, first.y));
      expect(g.index, 1);
      expect(g.firstTry, 1);

      final second = g.current!;
      final far = Offset(second.x > 0.5 ? 0.0 : 1.0, second.y > 0.5 ? 0.0 : 1.0);
      g = g.tap(far);
      expect(g.lastMiss, far);
      expect(g.showHint, isFalse);
      g = g.tap(far);
      expect(g.showHint, isTrue);
      g = g.tap(Offset(second.x, second.y));
      expect(g.firstTry, 1, reason: 'found, but not first time');
      expect(g.missesNow, 0);

      g = g.tap(Offset(g.current!.x, g.current!.y));
      expect(g.done, isTrue);
      expect(g.current, isNull);
      expect(g.tap(Offset.zero), same(g));
    });

    test('distance is measured in the same units across and down', () {
      final g = FindItGame.start(const [ImageLabel(text: 'x', x: 0.5, y: 0.5)]);
      // 0.15 down on a 4:3 picture is 0.1125 of the width: inside the radius.
      expect(g.tap(const Offset(0.5, 0.65)).done, isTrue);
      expect(g.tap(const Offset(0.5, 0.68)).done, isFalse);
    });

    testWidgets('tapping the right spots finishes and counts for the day', (tester) async {
      tester.view.physicalSize = const Size(1170, 3000);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final prefs = await testPrefs();
      final db = await seededFirestore();
      await db.collection('articles').doc('volcano').update({
        'hero': {
          'altText': 'Volcano',
          'labels': [for (final l in labels.take(2)) {'text': l.text, 'x': l.x, 'y': l.y}],
        },
      });
      await tester.pumpWidget(testApp(FindItPage(articleId: 'volcano', random: Random(1)), overrides: [
        prefsProvider.overrideWithValue(prefs),
        firestoreProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => testNow),
      ]));
      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(tester.element(find.byType(FindItPage)));
      final picture = find.byKey(const ValueKey('findItPicture'));
      final box = tester.getRect(picture);
      for (var i = 0; i < 2; i++) {
        final prompt = tester.widget<Text>(find.textContaining('Find: ')).data!;
        final label = labels.firstWhere((l) => prompt == 'Find: ${l.text}');
        await tester.tapAt(box.topLeft + Offset(label.x * box.width, label.y * box.height));
        await tester.pumpAndSettle();
      }
      expect(find.text('All found!'), findsOneWidget);
      expect(find.text('You found 2 of 2 on the first try.'), findsOneWidget);
      expect(container.read(readerActivityProvider).quizzesOn, [dateKey(testNow)]);
    });

    testWidgets('pictures page lists labelled articles only', (tester) async {
      final prefs = await testPrefs();
      final db = await seededFirestore();
      await db.collection('articles').doc('plate').update({
        'hero': {
          'altText': 'Plates',
          'labels': [for (final l in labels) {'text': l.text, 'x': l.x, 'y': l.y}],
        },
      });
      await tester.pumpWidget(testApp(const PicturesPage(), overrides: [
        prefsProvider.overrideWithValue(prefs),
        firestoreProvider.overrideWithValue(db),
      ]));
      await tester.pumpAndSettle();
      expect(find.byType(PictureCard), findsOneWidget);
      expect(find.text('Tectonic plates'), findsOneWidget);
      expect(find.text('3 labels'), findsOneWidget);
    });
  });

  group('reading activity dates', () {
    test('old saved activity still loads; new fields round-trip', () {
      final legacy = ReaderActivity.fromJson(jsonDecode('{"finished":["a"],"days":["2026-12-01"]}'));
      expect(legacy.finished, {'a'});
      expect(legacy.finishedOn, isEmpty);
      const a = ReaderActivity(
        finished: {'a', 'b'},
        days: {'2026-12-08', '2026-12-09'},
        finishedOn: {'a': '2026-12-01', 'b': '2026-12-08'},
        quizzesOn: ['2026-12-09'],
      );
      expect(ReaderActivity.fromJson(jsonDecode(jsonEncode(a.toJson()))), a);
      expect(a.finishedSince('2026-12-03'), ['b']);
      expect(a.quizzesSince('2026-12-03'), 1);
    });
  });

  group('family report', () {
    testWidgets('each reader\'s week, with a question to talk about', (tester) async {
      final prefs = await testPrefs();
      final db = await seededFirestore();
      tester.view.physicalSize = const Size(1170, 3000);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(testApp(const FamilyReportPage(), overrides: [
        prefsProvider.overrideWithValue(prefs),
        firestoreProvider.overrideWithValue(db),
        ...premiumOverrides(billing: ScriptedBilling(), remote: ScriptedRemote()),
      ]));
      final c = ProviderScope.containerOf(tester.element(find.byType(FamilyReportPage)));
      await c.read(activityProvider.notifier).finishArticle('volcano');
      await c.read(activityProvider.notifier).recordActivity();
      await tester.pumpAndSettle();

      expect(find.text('Reader'), findsOneWidget);
      expect(find.text('Read on 1 day'), findsOneWidget);
      expect(find.text('1 article finished'), findsOneWidget);
      expect(find.text('• Volcanoes'), findsOneWidget);
      expect(find.text('1 quiz finished'), findsOneWidget);
      expect(find.text('Ask Reader: "Fact?" (from Volcanoes)'), findsOneWidget);
      await tester.tap(find.text('Show the answer'));
      await tester.pump();
      expect(find.text('Answer: 42'), findsOneWidget);
    });

    test('the report week is the last seven days, today last', () {
      final week = reportWeek(DateTime(2026, 12, 9, 15));
      expect(week.first, DateTime(2026, 12, 3));
      expect(week.last, DateTime(2026, 12, 9));
    });
  });

  group('side-by-side reading', () {
    late PrefsService prefs;
    setUp(() async => prefs = await testPrefs());

    Future<void> pumpWith(WidgetTester tester, Map<String, dynamic> vi) async {
      final db = await seededFirestore();
      await db.collection('articles').doc('volcano').update({
        'i18n': {'vi': vi},
      });
      await prefs.setBilingual(true);
      await tester.pumpWidget(testApp(const ArticlePage(articleId: 'volcano'), overrides: [
        prefsProvider.overrideWithValue(prefs),
        firestoreProvider.overrideWithValue(db),
        ...premiumOverrides(billing: ScriptedBilling(), remote: ScriptedRemote()),
      ]));
      await tester.pumpAndSettle();
    }

    testWidgets('shows the Vietnamese under the English when the article is translated', (tester) async {
      await pumpWith(tester, {
        'title': 'Núi lửa',
        'summary': 'Về núi lửa.',
        'sections': [
          {'heading': 'Tổng quan', 'body': 'Nội dung núi lửa.'},
        ],
      });
      expect(find.byType(SecondLanguageText), findsNWidgets(3));
      expect(find.textContaining('Về núi lửa.', findRichText: true), findsOneWidget);
      expect(find.textContaining('Tổng quan', findRichText: true), findsOneWidget);
    });

    testWidgets('a half-translated article is never mixed in', (tester) async {
      await pumpWith(tester, {
        'summary': 'Về núi lửa.',
        'sections': [
          {'heading': 'Tổng quan'},
        ],
      });
      expect(find.byType(SecondLanguageText), findsNothing);
    });

    testWidgets('off by default', (tester) async {
      final db = await seededFirestore();
      await tester.pumpWidget(testApp(const ArticlePage(articleId: 'volcano'), overrides: [
        prefsProvider.overrideWithValue(prefs),
        firestoreProvider.overrideWithValue(db),
        ...premiumOverrides(billing: ScriptedBilling(), remote: ScriptedRemote()),
      ]));
      await tester.pumpAndSettle();
      expect(find.byType(SecondLanguageText), findsNothing);
    });
  });
}
