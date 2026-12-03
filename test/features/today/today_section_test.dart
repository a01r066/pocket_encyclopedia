import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_encyclopedia/core/clock/clock.dart';
import 'package:pocket_encyclopedia/core/storage/prefs_service.dart';
import 'package:pocket_encyclopedia/features/today/presentation/widgets/today_section.dart';
import 'package:pocket_encyclopedia/shared/providers/firebase_providers.dart';

import '../../helpers/fixtures.dart';

void main() {
  late PrefsService prefs;

  setUp(() async => prefs = await testPrefs());

  Future<void> pump(WidgetTester tester) async {
    final db = await seededFirestore();
    await db.collection('quizzes').doc('q1').set({
      'title': 'Quiz one',
      'status': 'published',
      'order': 1,
      'questions': [
        {
          'prompt': 'Which is hot?',
          'options': ['Lava', 'Snow'],
          'correctIndex': 0,
          'explanation': 'Lava is molten rock.',
        },
      ],
    });
    await tester.pumpWidget(testApp(
      const Scaffold(body: SingleChildScrollView(child: TodaySection())),
      overrides: [
        firestoreProvider.overrideWithValue(db),
        prefsProvider.overrideWithValue(prefs),
        clockProvider.overrideWithValue(() => DateTime(2026, 12, 3, 9)),
      ],
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('shows the curiosity and an inline question, then ends',
      (tester) async {
    await pump(tester);
    expect(find.text('Curiosity of the day'), findsOneWidget);
    expect(find.text('Did you know?'), findsOneWidget);
    expect(find.text('Question of the day'), findsOneWidget);
    expect(find.text("That's all for today — new picks tomorrow."), findsOneWidget);

    await tester.tap(find.text('Lava'));
    await tester.pumpAndSettle();
    expect(find.text('Correct!'), findsOneWidget);
    expect(find.text('Lava is molten rock.'), findsOneWidget);
    expect(find.text('Play the full quiz'), findsOneWidget);
  });

  testWidgets('hide for today removes a card and undo brings it back',
      (tester) async {
    await pump(tester);
    await tester.tap(find.byTooltip('Card options').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hide for today'));
    await tester.pumpAndSettle();

    expect(find.text('Curiosity of the day'), findsNothing);
    expect(prefs.todayHidden, {'curiosity': '2026-12-03'});

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Curiosity of the day'), findsOneWidget);
  });

  testWidgets('everything off collapses to one button', (tester) async {
    await prefs.setTodayDisabled({'curiosity', 'question', 'continue_reading'});
    await pump(tester);
    expect(find.text('Curiosity of the day'), findsNothing);
    await tester.tap(find.text("Show Today's picks"));
    await tester.pumpAndSettle();
    expect(find.text('Curiosity of the day'), findsOneWidget);
  });

  testWidgets('continue reading shows the last article opened', (tester) async {
    await prefs.setLastRead({'id': 'other', 'title': 'Honeybees', 'categoryId': 'earth'});
    await pump(tester);
    expect(find.text('Continue reading'), findsOneWidget);
    expect(find.text('Honeybees'), findsOneWidget);
  });
}
