import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_admin/core/model/localized_text.dart';
import 'package:pocket_admin/features/articles/data/block_codec.dart';
import 'package:pocket_admin/features/articles/domain/article_checks.dart';
import 'package:pocket_admin/features/articles/domain/article_draft.dart';

typedef T = LocalizedText;

void main() {
  test('line formats become the app\'s block JSON and back', () {
    const table = BlockDraft(id: 'b', type: 'table', title: T(en: 'Peaks'), lines: T(en: 'Name | Height\nFuji | 3,776 m'));
    final json = BlockCodec.toJson(table, 'en')!;
    expect(json, {
      'id': 'b',
      'type': 'table',
      'caption': 'Peaks',
      'columns': ['Name', 'Height'],
      'rows': [
        {'cells': ['Fuji', '3,776 m']},
      ],
    });
    expect(BlockCodec.fromJson(json, const {}).lines.en, 'Name | Height\nFuji | 3,776 m');

    const infobox = BlockDraft(id: 'i', type: 'infobox', lines: T(en: 'Born: 1867\nField: physics'));
    expect(BlockCodec.toJson(infobox, 'en')!['items'], [
      {'label': 'Born', 'value': '1867'},
      {'label': 'Field', 'value': 'physics'},
    ]);
    const timeline = BlockDraft(id: 't', type: 'timeline', lines: T(en: '1883 | Krakatoa | Heard far away'));
    expect((BlockCodec.toJson(timeline, 'en')!['items'] as List).single,
        {'date': '1883', 'title': 'Krakatoa', 'text': 'Heard far away'});
    // Translations carry text only; the type comes from English.
    const callout = BlockDraft(id: 'c', type: 'callout', tone: 'tip', text: T(en: 'Hot', vi: 'Nóng'));
    expect(BlockCodec.toJson(callout, 'vi'), {'title': '', 'text': 'Nóng'});
  });

  test('problems name what keeps a block from showing', () {
    expect(BlockCodec.problems(const BlockDraft(type: 'table', lines: T(en: 'A | B\n1')), 'en'),
        ['row "1" has 1 cells, not 2']);
    expect(BlockCodec.problems(const BlockDraft(type: 'infobox', lines: T(en: 'no colon')), 'en'),
        ['line "no colon" needs "Label: value"']);
    expect(BlockCodec.problems(const BlockDraft(type: 'quote'), 'en'), ['has no text']);
    expect(BlockCodec.problems(const BlockDraft(type: 'html'), 'en'), ['has an unknown type "html"']);
    expect(BlockCodec.problems(const BlockDraft(type: 'list', lines: T(en: 'a\nb')), 'en'), isEmpty);
  });

  test('checks catch broken citations, duplicate source ids, broken blocks and partial translations', () {
    final a = ArticleDraft(
      id: 'v',
      categoryId: 'earth',
      title: const T(en: 'Volcanoes', vi: 'Núi lửa'),
      summary: const T(en: 'Hot', vi: 'Nóng'),
      sources: const [SourceRef(title: 'USGS', id: 'usgs'), SourceRef(title: 'Again', id: 'usgs'), SourceRef(title: 'NASA', id: 'nasa')],
      sections: [
        SectionDraft(
          heading: const T(en: 'A'),
          body: const T(en: 'Magma [^usgs] and [^gone].'),
          blocks: const [BlockDraft(type: 'table', lines: T(en: 'A | B'))],
        ),
      ],
    );
    final messages = [for (final c in checkArticle(a, isNew: false)) c.message];
    expect(messages, contains('Two sources share the id "usgs".'));
    expect(messages, contains('Citation [^gone] in the English text names no source.'));
    expect(messages, contains('Source "nasa" is never cited in the text.'));
    expect(messages.any((m) => m.startsWith('Section 1, block 1 (Table) needs a header line')), isTrue);
    expect(messages.any((m) => m.startsWith('Readers using Vietnamese see this article in English')), isTrue);
    expect(checkArticle(a, isNew: false).canPublish, isFalse);
    expect(isFullyTranslated(a), isFalse);
    expect(isFullyTranslated(a.copyWith(sections: [
      const SectionDraft(heading: T(en: 'A', vi: 'A'), body: T(en: 'x', vi: 'y')),
    ])), isTrue);
  });
}
