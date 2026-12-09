import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_admin/app/router.dart';

import 'helpers.dart';

void go(WidgetTester tester, String path) =>
    GoRouter.of(tester.element(find.byType(Navigator).first)).go(path);

Future<void> typeInto(WidgetTester tester, String label, String text) async {
  await tester.enterText(find.widgetWithText(TextField, label).first, text);
  await tester.pump();
}

void main() {
  testWidgets('signed-out visitors see the sign-in page', (tester) async {
    await pumpPortal(tester, db: await seeded());
    expect(find.text('Sign in with Google'), findsOneWidget);
  });

  testWidgets('accounts without a role are kept out', (tester) async {
    await pumpPortal(tester, staff: reader, db: await seeded());
    expect(find.text('No staff access yet'), findsOneWidget);
    expect(find.textContaining('rita@example.com'), findsOneWidget);
  });

  testWidgets('editors see the content pages but not Users', (tester) async {
    await pumpPortal(tester, staff: editor, db: await seeded());
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Users'), findsNothing);
    go(tester, Paths.users);
    await tester.pumpAndSettle();
    expect(find.textContaining('Hello'), findsOneWidget, reason: 'redirected to the dashboard');
  });

  testWidgets('an editor writes a bilingual draft and sends it for review', (tester) async {
    final db = await seeded();
    await pumpPortal(tester, staff: editor, db: db);
    go(tester, Paths.newArticle);
    await tester.pumpAndSettle();

    await typeInto(tester, 'Title · English *', 'Hot springs');
    await typeInto(tester, 'Title · Tiếng Việt', 'Suối nước nóng');
    expect(find.widgetWithText(TextField, 'hot-springs'), findsOneWidget, reason: 'id follows the title');
    await typeInto(tester, 'Summary · English', 'Water warmed underground.');

    await tester.tap(find.widgetWithText(DropdownButtonFormField<String>, 'Category *'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Planet Earth').last);
    await tester.pumpAndSettle();

    expect(find.text('Publish'), findsNothing, reason: 'editors cannot publish');
    await tester.tap(find.widgetWithText(OutlinedButton, 'Send for review'));
    await tester.pumpAndSettle();

    final doc = (await db.doc('articles/hot-springs').get()).data()!;
    expect(doc['status'], 'review');
    expect(doc['title'], 'Hot springs');
    expect((doc['i18n'] as Map)['vi'], {'title': 'Suối nước nóng'});
    expect(doc['updatedBy'], 'ed');
    expect(doc['searchTerms'], containsAll(['hot', 'spring', 'suối', 'nước', 'nóng']));
    expect(doc['publishedAt'], isNull);
    expect(find.text('In review'), findsWidgets);
  });

  testWidgets('published articles are read-only for editors', (tester) async {
    await pumpPortal(tester, staff: editor, db: await seeded());
    go(tester, Paths.article('volcanoes'));
    await tester.pumpAndSettle();
    expect(find.textContaining('can only be changed by an admin'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Save'), findsNothing);
  });

  testWidgets('an admin publishes after the checks pass and signs off the review', (tester) async {
    final db = await seeded();
    await pumpPortal(tester, staff: admin, db: db);
    go(tester, Paths.article('rivers'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Before publishing: Add an English summary.'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Publish'));
    await tester.pumpAndSettle();
    expect((await db.doc('articles/rivers').get()).data()!['status'], 'draft', reason: 'blocked by checks');

    await typeInto(tester, 'Summary · English', 'Fresh water flowing to the sea.');
    await tester.tap(find.widgetWithText(OutlinedButton, 'Add section'));
    await tester.pumpAndSettle();
    await typeInto(tester, 'Text · English *', 'Rain collects into streams.');
    await tester.tap(find.widgetWithText(FilledButton, 'Publish'));
    await tester.pumpAndSettle();
    var doc = (await db.doc('articles/rivers').get()).data()!;
    expect(doc['status'], 'published');
    expect(doc['publishedAt'], isNotNull);
    expect(doc['reviewedAt'], isNull);

    await tester.ensureVisible(find.widgetWithText(OutlinedButton, 'Mark reviewed'));
    await tester.tap(find.widgetWithText(OutlinedButton, 'Mark reviewed'));
    await tester.pumpAndSettle();
    doc = (await db.doc('articles/rivers').get()).data()!;
    expect(doc['reviewedAt'], isNotNull);
    expect(doc['reviewedBy'], 'ada');
  });

  testWidgets('the articles list filters by status', (tester) async {
    await pumpPortal(tester, staff: editor, db: await seeded());
    go(tester, '${Paths.articles}?status=draft');
    await tester.pumpAndSettle();
    expect(find.text('Rivers'), findsOneWidget);
    expect(find.text('Volcanoes'), findsNothing);
  });
}
