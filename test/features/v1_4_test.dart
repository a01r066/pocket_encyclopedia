import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_encyclopedia/core/clock/clock.dart';
import 'package:pocket_encyclopedia/core/storage/prefs_service.dart';
import 'package:pocket_encyclopedia/core/widgets/parental_gate.dart';
import 'package:pocket_encyclopedia/features/answers/domain/answer.dart';
import 'package:pocket_encyclopedia/features/answers/presentation/widgets/answer_card.dart';
import 'package:pocket_encyclopedia/features/encyclopedia/domain/entities/reading_level.dart';
import 'package:pocket_encyclopedia/features/paths/domain/learning_path.dart';
import 'package:pocket_encyclopedia/features/paths/presentation/pages/path_page.dart';
import 'package:pocket_encyclopedia/features/profiles/presentation/providers/profiles_providers.dart';
import 'package:pocket_encyclopedia/features/progress/data/reminder_service.dart';
import 'package:pocket_encyclopedia/features/progress/domain/reader_activity.dart';
import 'package:pocket_encyclopedia/features/progress/presentation/providers/activity_providers.dart';
import 'package:pocket_encyclopedia/features/progress/presentation/providers/reminder_providers.dart';
import 'package:pocket_encyclopedia/features/search/domain/entities/search_query.dart';
import 'package:pocket_encyclopedia/features/search/presentation/pages/search_page.dart';
import 'package:pocket_encyclopedia/shared/providers/firebase_providers.dart';

import '../helpers/fixtures.dart';
import '../helpers/premium_fakes.dart';

class FakeReminders implements ReminderService {
  bool allow = true;
  int? scheduled;
  String? title;
  var cancels = 0;

  @override
  Future<bool> requestPermission() async => allow;

  @override
  Future<void> scheduleDaily(int minutes, {required String title, required String body}) async {
    scheduled = minutes;
    this.title = title;
  }

  @override
  Future<void> cancel() async {
    cancels++;
    scheduled = null;
  }
}

void main() {
  group('streaks', () {
    final today = DateTime(2026, 12, 9);
    Set<String> days(List<int> back) =>
        {for (final b in back) dateKey(DateTime(today.year, today.month, today.day - b))};

    test('counts days in a row; today not read yet keeps yesterday\'s streak', () {
      expect(Streak.from(days([0, 1, 2]), today), Streak(days: 3, doneToday: true));
      final pending = Streak.from(days([1, 2, 3, 4]), today);
      expect(pending.days, 4);
      expect(pending.doneToday, isFalse);
      expect(Streak.from(days([2, 3]), today).days, 0, reason: 'two days missed');
      expect(Streak.from(const {}, today), Streak.none);
    });

    test('one rest day a week carries the streak; a second within the week does not', () {
      final rested = Streak.from(days([0, 1, 3, 4]), today);
      expect(rested.days, 4);
      expect(rested.restDays, [dateKey(DateTime(2026, 12, 7))]);

      // Rest days 2 and 5 are only three days apart: the streak stops at the second.
      expect(Streak.from(days([0, 1, 3, 4, 6, 7]), today).days, 4);
      // Nine days apart: both carried (11 reading days).
      expect(Streak.from(days([0, 1, 3, 4, 5, 6, 7, 8, 9, 10, 12]), today).days, 11);
    });
  });

  group('reading activity', () {
    late PrefsService prefs;
    setUp(() async => prefs = await testPrefs());

    ProviderContainer make() {
      final c = ProviderContainer.test(overrides: [
        prefsProvider.overrideWithValue(prefs),
        clockProvider.overrideWithValue(() => testNow),
      ]);
      c.listen(activityProvider, (_, _) {});
      return c;
    }

    test('kept per reader and saved on the device', () async {
      final c = make();
      await c.read(activityProvider.notifier).finishArticle('volcano');
      expect(c.read(readerActivityProvider).finished, {'volcano'});
      expect(c.read(streakProvider).days, 1);

      final mai = await c.read(profilesProvider.notifier).add(name: 'Mai', avatar: 1, level: ReadingLevel.junior);
      expect(c.read(readerActivityProvider), ReaderActivity.empty, reason: 'new reader starts fresh');
      await c.read(activityProvider.notifier).recordActivity();
      expect(c.read(readerActivityProvider).days, {dateKey(testNow)});
      expect(c.read(readerActivityProvider).finished, isEmpty);

      final again = make();
      expect(again.read(activityProvider)[mai!.id]!.days, hasLength(1));
      await again.read(activityProvider.notifier).forget(mai.id);
      expect(make().read(activityProvider).containsKey(mai.id), isFalse);
    });
  });

  group('answers', () {
    const heart = Answer(
      id: 'heart',
      question: 'How does the heart pump blood?',
      answer: 'Two pumps side by side.',
      juniorAnswer: 'It squeezes like a fist.',
      articleId: 'heart',
      searchTerms: ['heart', 'pump', 'blood', 'beat'],
    );
    const magnets = Answer(
      id: 'magnets',
      question: 'Why do magnets stick to the fridge?',
      answer: 'Steel has iron.',
      articleId: 'magnets',
      searchTerms: ['magnet', 'stick', 'fridge', 'iron'],
    );

    test('a question matching two keywords gets the best answer; one word does not', () {
      expect(Answer.bestFor(SearchQuery.parse('how does your heart pump?'), [magnets, heart]), heart);
      expect(Answer.bestFor(SearchQuery.parse('why do magnets stick'), [heart, magnets]), magnets);
      expect(Answer.bestFor(SearchQuery.parse('heart'), [heart]), isNull);
      expect(Answer.bestFor(SearchQuery.parse('heart of a magnet'), [heart, magnets]), isNull);
      expect(Answer.fromJson({'id': 'x', 'question': 'q', 'answer': '', 'articleId': 'a'}), isNull);
    });

    testWidgets('Search shows the answer card first, in the reader\'s level', (tester) async {
      final prefs = await testPrefs();
      final db = await seededFirestore();
      await db.collection('answers').doc('erupt').set({
        'question': 'Why do volcanoes erupt?',
        'answer': 'Magma rises and bursts out.',
        'juniorAnswer': 'Hot rock pushes up and out!',
        'articleId': 'volcano',
        'status': 'published',
        'searchTerms': ['volcano', 'erupt', 'eruption', 'magma'],
      });
      await tester.pumpWidget(testApp(const SearchPage(), overrides: [
        prefsProvider.overrideWithValue(prefs),
        firestoreProvider.overrideWithValue(db),
      ]));
      await tester.enterText(find.byType(TextField), 'Why do volcanoes erupt?');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(find.byType(AnswerCard), findsOneWidget);
      expect(find.text('Magma rises and bursts out.'), findsOneWidget);
      expect(find.text('Volcanoes'), findsOneWidget);

      final container = ProviderScope.containerOf(tester.element(find.byType(SearchPage)));
      await container.read(profilesProvider.notifier).setLevel(ReadingLevel.junior);
      await tester.pumpAndSettle();
      expect(find.text('Hot rock pushes up and out!'), findsOneWidget);
    });
  });

  group('learning paths', () {
    test('parse steps and follow the reader\'s progress', () {
      final p = LearningPath.fromJson({
        'id': 'p',
        'title': 'Planet',
        'steps': [
          {'articleId': 'a', 'note': 'first'},
          {'articleId': ''},
          {'articleId': 'b'},
          'junk',
        ],
        'free': true,
      })!;
      expect(p.steps.map((s) => s.articleId), ['a', 'b']);
      final halfway = p.progressFor({'a'});
      expect(halfway.doneCount, 1);
      expect(halfway.nextIndex, 1);
      expect(halfway.complete, isFalse);
      expect(p.progressFor({'a', 'b'}).complete, isTrue);
      expect(LearningPath.fromJson({'id': 'x', 'title': 'x', 'steps': []}), isNull);
    });

    Future<FakeFirebaseFirestore> pathsDb() async {
      final db = await seededFirestore();
      await db.collection('paths').doc('planet').set({
        'title': 'Restless planet',
        'description': 'Down through the layers.',
        'status': 'published',
        'order': 1,
        'free': true,
        'categoryId': 'earth',
        'steps': [
          {'articleId': 'plate', 'note': 'Start with the plates.'},
          {'articleId': 'volcano', 'note': 'Then the fire.'},
        ],
      });
      await db.collection('paths').doc('lamps').set({
        'title': 'Lab tricks',
        'status': 'published',
        'order': 2,
        'free': false,
        'steps': [
          {'articleId': 'lava-lamp'},
          {'articleId': 'plate'},
        ],
      });
      return db;
    }

    Future<ProviderContainer> show(WidgetTester tester, String id, {Set<String> finished = const {}}) async {
      final prefs = await testPrefs();
      final db = await pathsDb();
      tester.view.physicalSize = const Size(1170, 3000);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(testApp(PathPage(pathId: id), overrides: [
        prefsProvider.overrideWithValue(prefs),
        firestoreProvider.overrideWithValue(db),
        ...premiumOverrides(billing: ScriptedBilling(), remote: ScriptedRemote()),
      ]));
      final c = ProviderScope.containerOf(tester.element(find.byType(PathPage)));
      for (final a in finished) {
        await c.read(activityProvider.notifier).finishArticle(a);
      }
      await tester.pumpAndSettle();
      return c;
    }

    testWidgets('shows steps, progress and the next article', (tester) async {
      await show(tester, 'planet', finished: {'plate'});
      expect(find.text('Down through the layers.'), findsOneWidget);
      expect(find.text('Tectonic plates'), findsOneWidget);
      expect(find.text('Then the fire.'), findsOneWidget);
      expect(find.text('1 of 2 read'), findsOneWidget);
      expect(find.text('Next: Volcanoes'), findsOneWidget);
    });

    testWidgets('a finished path says so', (tester) async {
      await show(tester, 'planet', finished: {'plate', 'volcano'});
      expect(find.text('You finished this path!'), findsOneWidget);
      expect(find.text('2 of 2 read'), findsOneWidget);
    });

    testWidgets('a Premium path without Premium asks a grown-up first', (tester) async {
      await show(tester, 'lamps');
      await tester.tap(find.text('Unlock with Premium'));
      await tester.pumpAndSettle();
      expect(find.byType(ParentalGateDialog), findsOneWidget);
    });
  });

  group('reminder', () {
    late PrefsService prefs;
    late FakeReminders reminders;
    setUp(() async {
      prefs = await testPrefs();
      reminders = FakeReminders();
    });

    ProviderContainer make() => ProviderContainer.test(overrides: [
          prefsProvider.overrideWithValue(prefs),
          reminderServiceProvider.overrideWithValue(reminders),
        ]);

    test('turns on at a time, survives a restart, and turns off', () async {
      final c = make();
      expect(c.read(reminderProvider), isNull);
      expect(await c.read(reminderProvider.notifier).enable(17 * 60 + 30, title: 'T', body: 'B'), isTrue);
      expect(reminders.scheduled, 17 * 60 + 30);
      expect(make().read(reminderProvider), 17 * 60 + 30);
      await c.read(reminderProvider.notifier).disable();
      expect(reminders.cancels, 1);
      expect(make().read(reminderProvider), isNull);
    });

    test('nothing is scheduled when notifications are not allowed', () async {
      reminders.allow = false;
      final c = make();
      expect(await c.read(reminderProvider.notifier).enable(600, title: 'T', body: 'B'), isFalse);
      expect(reminders.scheduled, isNull);
      expect(c.read(reminderProvider), isNull);
    });
  });
}
