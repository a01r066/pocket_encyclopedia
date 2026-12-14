import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_admin/app/router.dart';

import 'helpers.dart';

void go(WidgetTester tester, String path) =>
    GoRouter.of(tester.element(find.byType(Navigator).first)).go(path);

void main() {
  testWidgets('the review queue lists items waiting and drafts sent back', (tester) async {
    final db = await seeded();
    await db.doc('articles/caves').set({
      'title': 'Caves', 'status': 'review', 'categoryId': 'earth', 'sections': <Object>[],
      'updatedAt': Timestamp.fromDate(DateTime(2026, 12, 1)),
    });
    await db.doc('quizzes/q1').set({'title': 'Rocks quiz', 'status': 'review', 'questions': <Object>[]});
    await db.doc('articles/rivers').update({'reviewNote': {'text': 'Add a source for the length.', 'action': 'requestChanges'}});
    await pumpPortal(tester, staff: admin, db: db);
    go(tester, Paths.reviewQueue);
    await tester.pumpAndSettle();
    expect(find.text('Waiting for review (2)'), findsOneWidget);
    expect(find.text('Caves'), findsOneWidget);
    expect(find.text('Rocks quiz'), findsOneWidget);
    expect(find.text('Sent back with changes (1)'), findsOneWidget);
    expect(find.textContaining('Add a source for the length.'), findsOneWidget);
    await tester.tap(find.text('Caves'));
    await tester.pumpAndSettle();
    expect(find.textContaining('caves'), findsWidgets);
  });

  testWidgets('staff work through reader feedback by status', (tester) async {
    final db = await seeded();
    await db.doc('feedback/r1').set({
      'articleId': 'volcanoes', 'articleTitle': 'Volcanoes', 'kind': 'mistake', 'message': 'The date is wrong.',
      'language': 'en', 'status': 'new', 'createdAt': Timestamp.now(),
    });
    await pumpPortal(tester, staff: editor, db: db);
    go(tester, Paths.feedback);
    await tester.pumpAndSettle();
    expect(find.text('Something is wrong · Volcanoes'), findsOneWidget);
    await tester.tap(find.byTooltip('Mark as'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fixed').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'What was done'), 'Corrected to 1883.');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Fixed'));
    await tester.pumpAndSettle();
    final doc = (await db.doc('feedback/r1').get()).data()!;
    expect(doc['status'], 'resolved');
    expect(doc['note'], 'Corrected to 1883.');
    expect(doc['handledBy'], 'ed');
    expect(find.text('No reports here.'), findsOneWidget);
  });

  testWidgets('admins choose the featured article and editors\' picks', (tester) async {
    final db = await seeded();
    await pumpPortal(tester, staff: admin, db: db);
    go(tester, Paths.homeSections);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Volcanoes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add article'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Volcanoes').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    final doc = (await db.doc('config/explore').get()).data()!;
    expect(doc['featuredId'], 'volcanoes');
    expect(doc['editorsPickIds'], ['volcanoes']);
    expect(doc['updatedBy'], 'ada');
  });

  testWidgets('translations show what still needs Vietnamese', (tester) async {
    final db = await seeded();
    await db.doc('articles/volcanoes').update({'translation': {'vi': 'complete', 'viOutdated': false}});
    await db.doc('articles/rivers').update({'translation': {'vi': 'partial', 'viOutdated': false}});
    await pumpPortal(tester, staff: editor, db: db);
    go(tester, Paths.translations);
    await tester.pumpAndSettle();
    expect(find.text('Rivers'), findsOneWidget);
    expect(find.text('Volcanoes'), findsNothing);
    await tester.tap(find.text('Only those needing work'));
    await tester.pumpAndSettle();
    expect(find.text('Volcanoes'), findsOneWidget);
  });

  testWidgets('the dashboard shows anonymous reading counts; editors have no audit log', (tester) async {
    final db = await seeded();
    final today = DateTime.now().toUtc().toIso8601String().substring(0, 10);
    await db.doc('stats/daily/days/$today').set({
      'day': today, 'totalViews': 12, 'searches': 5, 'zeroResults': 1,
      'views': {'volcanoes': 12}, 'zeroTerms': {'dragons': 1},
    });
    await pumpPortal(tester, staff: editor, db: db);
    expect(find.text('Reading, last 7 days'), findsOneWidget);
    expect(find.text('12'), findsWidgets);
    expect(find.text('dragons · 1'), findsOneWidget);
    expect(find.text('Audit log'), findsNothing);
    go(tester, Paths.audit);
    await tester.pumpAndSettle();
    expect(find.text('Overview'), findsOneWidget);
  });

  testWidgets('admins read the audit log', (tester) async {
    final db = await seeded();
    await db.collection('adminAudit').add({'action': 'setUserRole', 'by': 'ada', 'target': 'u2', 'email': 'ed@example.com',
      'from': 'none', 'to': 'editor', 'at': Timestamp.now()});
    await pumpPortal(tester, staff: admin, db: db);
    go(tester, Paths.audit);
    await tester.pumpAndSettle();
    expect(find.text('setUserRole · ed@example.com'), findsOneWidget);
  });

  testWidgets('the media library lists pictures and flags missing licence details', (tester) async {
    final db = await seeded();
    await db.doc('media/m1').set({
      'url': 'https://example.com/a.png', 'path': 'content/uploads/media/m1-a.png', 'title': 'Basalt columns',
      'alt': 'Rock columns', 'credit': '', 'licence': 'cc-by', 'sourceUrl': '', 'bytes': 10,
      'updatedAt': Timestamp.now(),
    });
    await pumpPortal(tester, staff: editor, db: db);
    go(tester, Paths.media);
    await tester.pumpAndSettle();
    expect(find.text('Basalt columns'), findsOneWidget);
    expect(find.text('Needs details'), findsOneWidget);
  });
}
