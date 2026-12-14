import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_admin/app/router.dart';
import 'package:pocket_admin/core/model/content_status.dart';
import 'package:pocket_admin/core/model/localized_text.dart';
import 'package:pocket_admin/features/collections/data/collection_codec.dart';

import 'helpers.dart';
import 'other_pages_test.dart' show go, typeInto;

void main() {
  test('collection codec writes the shape the app reads and keeps unknown fields', () {
    final c = CollectionCodec.fromDoc('wonders', {
      'title': 'Wonders',
      'articleIds': ['a', 'b'],
      'status': 'published',
      'order': 2,
      'i18n': {
        'vi': {'title': 'Kỳ quan'},
      },
      'legacy': 'kept',
    });
    expect(c.title, const LocalizedText(en: 'Wonders', vi: 'Kỳ quan'));
    expect(c.status, ContentStatus.published);
    final doc = CollectionCodec.toDoc(c);
    expect(doc['articleIds'], ['a', 'b']);
    expect(doc.containsKey('free'), isFalse);
    expect(doc.containsKey('version'), isFalse);
    expect(doc['legacy'], 'kept');
  });

  testWidgets('an editor drafts a collection', (tester) async {
    final db = await seeded();
    await pumpPortal(tester, staff: editor, db: db);
    go(tester, Paths.newCollection);
    await tester.pumpAndSettle();
    await typeInto(tester, 'Title · English *', 'Fire and ice');
    await tester.tap(find.text('Add article'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Volcano').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    final doc = (await db.doc('collections/fire-and-ice').get()).data()!;
    expect(doc['status'], 'draft');
    expect(doc['articleIds'], ['volcanoes']);
    expect(doc['updatedBy'], 'ed');
    expect(doc['updatedAt'], isA<Timestamp>());
  });
}
