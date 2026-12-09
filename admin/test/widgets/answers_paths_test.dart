import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_admin/app/router.dart';
import 'package:pocket_admin/core/model/localized_text.dart';
import 'package:pocket_admin/features/answers/data/answer_codec.dart';
import 'package:pocket_admin/features/answers/domain/answer_draft.dart';
import 'package:pocket_admin/features/paths/data/path_codec.dart';
import 'package:pocket_admin/features/paths/domain/path_draft.dart';

import 'helpers.dart';
import 'other_pages_test.dart' show go, typeInto;

void main() {
  test('answer search terms come from both questions and the keywords', () {
    const a = AnswerDraft(
      id: 'erupt',
      question: LocalizedText(en: 'Why do volcanoes erupt?', vi: 'Vì sao núi lửa phun trào?'),
      keywords: ['Eruptions', 'lava'],
    );
    expect(a.searchTerms, containsAll(['volcano', 'erupt', 'eruption', 'lava', 'núi', 'lửa']));
    expect(a.searchTerms, isNot(contains('why')));
    final doc = AnswerCodec.toDoc(a);
    expect(doc['searchTerms'], a.searchTerms);
    expect(doc['juniorAnswer'], isNull);
    expect(AnswerCodec.fromDoc('erupt', doc), a);
  });

  test('path steps keep their order and notes in both languages', () {
    const p = PathDraft(
      id: 'planet',
      title: LocalizedText(en: 'Planet', vi: 'Hành tinh'),
      steps: [
        PathStepDraft(articleId: 'b', note: LocalizedText(en: 'Second', vi: 'Thứ hai')),
        PathStepDraft(articleId: 'a'),
      ],
      quizId: 'q',
    );
    final doc = PathCodec.toDoc(p);
    expect(doc['steps'], [
      {'articleId': 'b', 'note': 'Second'},
      {'articleId': 'a', 'note': ''},
    ]);
    expect(PathCodec.fromDoc('planet', doc), p);
  });

  testWidgets('an editor drafts an answer linked to an article', (tester) async {
    final db = await seeded();
    await pumpPortal(tester, staff: editor, db: db);
    go(tester, Paths.newAnswer);
    await tester.pumpAndSettle();
    await typeInto(tester, 'Question · English *', 'Why do volcanoes erupt?');
    await typeInto(tester, 'Answer (two or three sentences) · English *', 'Magma rises and bursts out.');
    await tester.tap(find.text('Choose article'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Volcano').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    final doc = (await db.doc('answers/why-do-volcanoes-erupt').get()).data()!;
    expect(doc['status'], 'draft');
    expect(doc['articleId'], 'volcanoes');
    expect(doc['searchTerms'], containsAll(['volcano', 'erupt']));
  });

  testWidgets('a path needs at least two articles', (tester) async {
    final db = await seeded();
    await pumpPortal(tester, staff: editor, db: db);
    go(tester, Paths.newPath);
    await tester.pumpAndSettle();
    await typeInto(tester, 'Title · English *', 'Rivers and fire');
    expect(find.textContaining('Add at least 2 articles'), findsOneWidget);
    for (final name in ['Volcano', 'River']) {
      await tester.ensureVisible(find.text('Add article'));
      await tester.tap(find.text('Add article'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining(name).last);
      await tester.pumpAndSettle();
    }
    expect(find.textContaining('Add at least 2 articles'), findsNothing);
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    final doc = (await db.doc('paths/rivers-and-fire').get()).data()!;
    expect([for (final s in doc['steps'] as List) (s as Map)['articleId']], ['volcanoes', 'rivers']);
    expect(doc['free'], isFalse);
  });
}
