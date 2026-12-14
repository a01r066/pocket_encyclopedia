import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_encyclopedia/core/clock/clock.dart';
import 'package:pocket_encyclopedia/features/auth/domain/entities/app_user.dart';
import 'package:pocket_encyclopedia/features/auth/presentation/providers/auth_providers.dart';
import 'package:pocket_encyclopedia/features/bookmarks/presentation/pages/bookmarks_page.dart';
import 'package:pocket_encyclopedia/features/collections/domain/article_collection.dart';
import 'package:pocket_encyclopedia/features/collections/presentation/pages/collections_pages.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/domain/entities/article.dart';
import 'package:pocket_encyclopedia/features/history/domain/history_entry.dart';
import 'package:pocket_encyclopedia/features/history/presentation/providers/history_providers.dart';
import 'package:pocket_encyclopedia/features/search/domain/entities/title_match.dart';
import 'package:pocket_encyclopedia/features/search/presentation/pages/search_page.dart';
import 'package:pocket_encyclopedia/shared/providers/firebase_providers.dart';

import '../../helpers/fixtures.dart';

HistoryEntry e(String id, int minute, double progress) => HistoryEntry(
  articleId: id,
  title: id,
  categoryId: 'earth',
  progress: progress,
  language: 'en',
  readAt: DateTime.utc(2026, 12, 10, 9, minute),
);

const volcano = Article(id: 'volcano', title: 'Volcanoes', categoryId: 'earth', summary: 'Hot.');
const plate = Article(id: 'plate', title: 'Tectonic plates', categoryId: 'earth', summary: 'Slabs.');

void main() {
  group('history rules', () {
    test('newest reading wins per article; ties keep the furthest position', () {
      final merged = mergeHistory([
        [e('a', 5, 0.2), e('b', 1, 0.9)],
        [e('a', 7, 0.6), e('b', 1, 0.95), e('c', 3, 0.1)],
      ]);
      expect([for (final x in merged) x.articleId], ['a', 'c', 'b']);
      expect(merged.first.progress, 0.6);
      expect(merged.last.progress, 0.95);
      expect(mergeHistory([
        [for (var i = 0; i < 10; i++) e('x$i', i, 0)],
      ], limit: 3), hasLength(3));
    });

    test('entries round-trip and junk is dropped', () {
      final x = e('a', 1, 0.5);
      expect(HistoryEntry.fromJson(x.toJson()), x);
      expect(HistoryEntry.fromJson({'articleId': 'a'}), isNull);
      expect(HistoryEntry.fromJson('nope'), isNull);
      expect(HistoryEntry.fromJson({...x.toJson(), 'progress': 7})?.progress, 1);
      expect(e('a', 1, 0.5).resumable, isTrue);
      expect(e('a', 1, 0.95).finished, isTrue);
      expect(e('a', 1, 0.01).resumable, isFalse);
    });

    test('guests keep history on the device; signing in uploads it; newer account readings win', () async {
      final prefs = await testPrefs();
      final db = FakeFirebaseFirestore();
      final user = StreamController<AppUser?>.broadcast();
      var now = DateTime.utc(2026, 12, 10, 9);
      final c = ProviderContainer(overrides: [
        prefsProvider.overrideWithValue(prefs),
        firestoreProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => now),
        authStateChangesProvider.overrideWith((ref) => user.stream),
      ]);
      addTearDown(c.dispose);
      addTearDown(user.close);
      c.listen(historyProvider, (_, _) {});

      await c.read(deviceHistoryProvider.notifier).record(volcano, 0.4);
      expect(prefs.historyJson, contains('volcano'));
      expect(c.read(historyProvider).single.progress, 0.4);

      user.add(const AppUser(uid: 'u1'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final doc = await db.doc('users/u1/history/volcano').get();
      expect(doc.data()?['progress'], 0.4);

      // Another device read further later on.
      await db.doc('users/u1/history/plate').set({
        'articleId': 'plate', 'title': 'Tectonic plates', 'categoryId': 'earth', 'progress': 0.7,
        'language': 'vi', 'readAt': Timestamp.fromDate(DateTime.utc(2026, 12, 10, 10)),
      });
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect([for (final x in c.read(historyProvider)) x.articleId], ['plate', 'volcano']);
      expect(c.read(historyEntryProvider('plate'))?.language, 'vi');

      now = DateTime.utc(2026, 12, 10, 11);
      await c.read(deviceHistoryProvider.notifier).remove('plate');
      expect(c.read(historyProvider).map((x) => x.articleId), ['volcano']);
      await c.read(deviceHistoryProvider.notifier).clear();
      expect(c.read(historyProvider), isEmpty);
      expect((await db.collection('users/u1/history').get()).docs, isEmpty);
    });
  });

  group('collections', () {
    test('parsing and the next article to read', () {
      final c = ArticleCollection.fromJson({
        'id': 'w', 'title': 'Wonders', 'articleIds': ['a', '', 3, 'b'], 'coverUrl': 'http://insecure',
      })!;
      expect(c.articleIds, ['a', 'b']);
      expect(c.coverUrl, isNull);
      expect(ArticleCollection.fromJson({'id': 'x', 'title': ''}), isNull);
      expect(ArticleCollection.nextToRead(['a', 'b', 'c'], {'a'}.contains), 'b');
      expect(ArticleCollection.nextToRead(['a', 'b'], {'a', 'b'}.contains), 'a');
      expect(ArticleCollection.nextToRead([], (_) => false), isNull);
    });

    testWidgets('a collection shows progress from history and continues at the next article', (tester) async {
      tester.view.physicalSize = const Size(600, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final db = await seededFirestore();
      await db.doc('collections/earth').set({
        'title': 'Our planet', 'description': 'Rocks and fire', 'status': 'published', 'order': 1,
        'articleIds': ['volcano', 'plate', 'draft-one'],
      });
      final prefs = await testPrefs();
      await prefs.setHistoryJson('[${[e('volcano', 1, 1.0).toJson()].map((m) => '{"articleId":"volcano","title":"Volcanoes","categoryId":"earth","progress":1.0,"language":"en","readAt":${m['readAt']}}').join()}]');
      await tester.pumpWidget(testApp(
        const CollectionPage(collectionId: 'earth'),
        overrides: [
          firestoreProvider.overrideWithValue(db),
          prefsProvider.overrideWithValue(prefs),
          currentUserProvider.overrideWithValue(null),
        ],
      ));
      await tester.pumpAndSettle();
      expect(find.text('Our planet'), findsOneWidget);
      expect(find.text('1 of 2 read'), findsOneWidget, reason: 'the draft is not listed');
      expect(find.text('Continue'), findsOneWidget);
      expect(find.text('Tectonic plates'), findsOneWidget);
      expect(find.text('Unfinished draft'), findsNothing);

      await tester.tap(find.byTooltip('Save collection'));
      await tester.pump();
      expect(find.text('A grown-up can sign in to save collections.'), findsOneWidget);
    });
  });

  group('saved tab and search', () {
    testWidgets('guests see their device history under Saved', (tester) async {
      final prefs = await testPrefs();
      await tester.pumpWidget(testApp(
        const BookmarksPage(),
        overrides: [
          prefsProvider.overrideWithValue(prefs),
          firestoreProvider.overrideWithValue(FakeFirebaseFirestore()),
          currentUserProvider.overrideWithValue(null),
          authStateChangesProvider.overrideWith((ref) => Stream.value(null)),
        ],
      ));
      final container = ProviderScope.containerOf(tester.element(find.byType(BookmarksPage)));
      await container.read(deviceHistoryProvider.notifier).record(plate, 0.5);
      await tester.pumpAndSettle();
      expect(find.text('Sign in'), findsOneWidget, reason: 'saved articles need an account');
      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();
      expect(find.text('Tectonic plates'), findsOneWidget);
      expect(find.textContaining('50% read'), findsOneWidget);
      expect(find.textContaining('Kept on this device'), findsOneWidget);
    });

    test('title matching ignores case and Vietnamese accents and allows partial words', () {
      expect(titleMatches('Volcanoes', 'volc'), isTrue);
      expect(titleMatches('Núi lửa', 'nui lu'), isTrue);
      expect(titleMatches('Tectonic plates', 'plat tect'), isTrue);
      expect(titleMatches('Tectonic plates', 'lates'), isFalse);
      expect(titleMatches('Anything', '  '), isFalse);
      expect(foldForMatch('Đường Mặt Trời'), 'duong mat troi');
    });

    testWidgets('partial words get title suggestions; subjects filter the results', (tester) async {
      final db = await seededFirestore();
      final prefs = await testPrefs();
      await tester.pumpWidget(testApp(
        const SearchPage(),
        overrides: [
          firestoreProvider.overrideWithValue(db),
          prefsProvider.overrideWithValue(prefs),
          currentUserProvider.overrideWithValue(null),
        ],
      ));
      await tester.enterText(find.byType(TextField), 'volc');
      await tester.pumpAndSettle(const Duration(milliseconds: 400));
      expect(find.text('Titles'), findsOneWidget);
      expect(find.text('Volcanoes'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'lava');
      await tester.pumpAndSettle(const Duration(milliseconds: 400));
      expect(find.text('All subjects'), findsOneWidget);
      expect(find.text('Lava lamps'), findsOneWidget);
      await tester.tap(find.widgetWithText(ChoiceChip, 'Earth'));
      await tester.pumpAndSettle();
      expect(find.text('Lava lamps'), findsNothing);
      expect(find.text('Volcanoes'), findsOneWidget);
    });
  });
}
