import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_admin/app/router.dart';
import 'package:pocket_admin/core/model/content_status.dart';
import 'package:pocket_admin/core/model/localized_text.dart';
import 'package:pocket_admin/features/field_guides/data/guide_codec.dart';
import 'package:pocket_admin/features/field_guides/data/guides_repository.dart';
import 'package:pocket_admin/features/field_guides/domain/guide_draft.dart';

import 'helpers.dart';
import 'other_pages_test.dart' show go, typeInto;

void main() {
  test('codec writes the shape the app reads and keeps unknown fields', () {
    final g = GuideCodec.fromDoc('earth', {
      'title': 'Planet Earth',
      'description': 'Rocks',
      'articleIds': ['volcanoes', 'rivers'],
      'free': true,
      'status': 'published',
      'order': 1,
      'version': 3,
      'coverUrl': 'https://img/c.png',
      'i18n': {
        'vi': {'title': 'Trái Đất'},
        'fr': {'title': 'Terre'},
      },
      'legacy': 'kept',
    });
    expect(g.title, const LocalizedText(en: 'Planet Earth', vi: 'Trái Đất'));
    expect(g.status, ContentStatus.published);
    final doc = GuideCodec.toDoc(g);
    expect(doc['articleIds'], ['volcanoes', 'rivers']);
    expect(doc['version'], 3);
    expect(doc['free'], isTrue);
    expect(doc['legacy'], 'kept');
    expect((doc['i18n'] as Map)['vi'], {'title': 'Trái Đất'});
    expect((doc['i18n'] as Map)['fr'], {'title': 'Terre'});
  });

  test('changing the articles bumps the version; other edits do not', () {
    const before = GuideDraft(id: 'g', version: 2, articleIds: ['a', 'b']);
    expect(GuidesRepository.nextVersion(before.copyWith(free: true), before), 2);
    expect(GuidesRepository.nextVersion(before.copyWith(articleIds: ['b', 'a']), before), 3);
    expect(GuidesRepository.nextVersion(const GuideDraft(id: 'new'), null), 1);
  });

  testWidgets('an editor drafts a guide with articles', (tester) async {
    final db = await seeded();
    await pumpPortal(tester, staff: editor, db: db);
    go(tester, Paths.newGuide);
    await tester.pumpAndSettle();
    await typeInto(tester, 'Title · English *', 'Rivers and fire');
    await typeInto(tester, 'Title · Tiếng Việt', 'Sông và lửa');
    expect(find.textContaining('Add at least one article'), findsOneWidget);

    await tester.tap(find.text('Add article'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Volcano').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('Add at least one article'), findsNothing);

    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    final doc = (await db.doc('fieldGuides/rivers-and-fire').get()).data()!;
    expect(doc['status'], 'draft');
    expect(doc['articleIds'], ['volcanoes']);
    expect(doc['free'], isFalse);
    expect(doc['version'], 1);
    expect(doc['updatedBy'], 'ed');
    expect(doc['updatedAt'], isA<Timestamp>());
    expect(((doc['i18n'] as Map)['vi'] as Map)['title'], 'Sông và lửa');
  });
}
