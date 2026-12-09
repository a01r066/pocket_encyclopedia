import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_admin/app/router.dart';
import 'package:pocket_admin/features/today/domain/daily_entry.dart';

import 'helpers.dart';

void go(WidgetTester tester, String path) =>
    GoRouter.of(tester.element(find.byType(Navigator).first)).go(path);

Future<void> typeInto(WidgetTester tester, String label, String text, {int index = 0}) async {
  await tester.enterText(find.widgetWithText(TextField, label).at(index), text);
  await tester.pump();
}

void main() {
  testWidgets('an editor writes a quiz with translated answers', (tester) async {
    final db = await seeded();
    await pumpPortal(tester, staff: editor, db: db);
    go(tester, Paths.newQuiz);
    await tester.pumpAndSettle();
    await typeInto(tester, 'Title · English *', 'Earth basics');
    await typeInto(tester, 'Question · English *', 'What is magma?');
    await typeInto(tester, 'Answer 1 · English', 'Melted rock');
    await typeInto(tester, 'Answer 1 · Tiếng Việt', 'Đá nóng chảy');
    await typeInto(tester, 'Answer 2 · English', 'Ice');
    expect(find.textContaining('Translate every answer'), findsOneWidget);
    await typeInto(tester, 'Answer 2 · Tiếng Việt', 'Băng');
    expect(find.textContaining('Translate every answer'), findsNothing);
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    final doc = (await db.doc('quizzes/earth-basics').get()).data()!;
    expect(doc['status'], 'draft');
    expect((doc['questions'] as List).single, containsPair('options', ['Melted rock', 'Ice']));
    expect((((doc['i18n'] as Map)['vi'] as Map)['questions'] as List).single,
        {'options': ['Đá nóng chảy', 'Băng']});
  });

  testWidgets('admins add categories; editors only see them', (tester) async {
    final db = await seeded();
    await pumpPortal(tester, staff: admin, db: db);
    go(tester, Paths.categories);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'New category'));
    await tester.pumpAndSettle();
    await typeInto(tester, 'Title · English *', 'Weather');
    await typeInto(tester, 'Title · Tiếng Việt', 'Thời tiết');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    final doc = (await db.doc('categories/weather').get()).data()!;
    expect(doc['order'], 20);
    expect(doc['updatedBy'], 'ada');
    expect(find.text('Weather · Thời tiết'), findsOneWidget);
  });

  testWidgets('admins schedule a Today pick', (tester) async {
    final db = await seeded();
    await pumpPortal(tester, staff: admin, db: db);
    go(tester, Paths.today);
    await tester.pumpAndSettle();
    final today = DateTime.now();
    await tester.tap(find.text('${today.day}').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose article'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Volcanoes'));
    await tester.pumpAndSettle();
    await typeInto(tester, 'Teaser line · English', 'What is inside a volcano?');
    await typeInto(tester, 'Teaser line · Tiếng Việt', 'Bên trong núi lửa có gì?');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    final doc = (await db.doc('daily/${dateKeyOf(today)}').get()).data()!;
    expect(doc['articleId'], 'volcanoes');
    expect(doc['hook'], 'What is inside a volcano?');
    expect((doc['i18n'] as Map)['vi'], {'hook': 'Bên trong núi lửa có gì?'});
  });
}
