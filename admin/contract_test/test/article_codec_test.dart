import 'dart:convert';
import 'dart:io';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_admin/core/model/content_status.dart';
import 'package:pocket_admin/core/model/localized_text.dart';
import 'package:pocket_admin/features/articles/data/article_codec.dart';
import 'package:pocket_admin/features/articles/domain/article_draft.dart';
// The app's own reader: what the portal writes must read correctly there.
import 'package:pocket_encyclopedia/features/encyclopedia/data/datasources/encyclopedia_remote_datasource.dart';
import 'package:pocket_encyclopedia/features/search/domain/entities/search_query.dart';

typedef T = LocalizedText;

ArticleDraft volcano() => const ArticleDraft(
      id: 'volcanoes',
      categoryId: 'earth',
      status: ContentStatus.published,
      title: T(en: 'Volcanoes', vi: 'Núi lửa'),
      summary: T(en: 'Openings where melted rock escapes.', vi: 'Nơi đá nóng chảy thoát ra.'),
      readingMinutes: 4,
      hero: HeroDraft(
        imageUrl: 'https://example.com/v.png',
        altText: T(en: 'A volcano erupting', vi: 'Núi lửa phun trào'),
        labels: [
          LabelDraft(text: T(en: 'Crater', vi: 'Miệng núi lửa'), x: 0.5, y: 0.1),
          LabelDraft(text: T(en: 'Magma chamber'), x: 0.5, y: 0.9, detail: T(en: 'Hot rock')),
        ],
      ),
      sections: [
        SectionDraft(
          heading: T(en: 'Why they erupt', vi: 'Vì sao phun trào'),
          body: T(en: 'Magma rises because it is lighter.', vi: 'Magma nổi lên vì nhẹ hơn.'),
          juniorBody: T(en: 'Hot rock pushes up.'),
        ),
        SectionDraft(heading: T(en: 'Kinds'), body: T(en: 'Shield and cone.')),
      ],
      keyFacts: [KeyFactDraft(label: T(en: 'Active', vi: 'Đang hoạt động'), value: T(en: 'About 1,350'))],
      glossary: [GlossaryDraft(term: T(en: 'magma', vi: 'magma'), definition: T(en: 'Melted rock underground.'))],
      relatedIds: ['earthquakes', 'volcanoes'],
      sources: [SourceRef(title: 'USGS', url: 'https://usgs.gov'), SourceRef()],
      keywords: ['lava', 'eruption'],
      creditLine: T(en: 'Text © 2026 Pocket', vi: 'Nội dung © 2026 Pocket'),
    );

void main() {
  test('round-trips through the Firestore shape', () {
    final doc = ArticleCodec.toDoc(volcano());
    final back = ArticleCodec.fromDoc('volcanoes', doc);
    expect(back.copyWith(relatedIds: ['earthquakes', 'volcanoes'], sources: volcano().sources),
        volcano());
    expect(doc['relatedIds'], ['earthquakes'], reason: 'an article never relates to itself');
    expect(doc['sources'], [
      {'title': 'USGS', 'url': 'https://usgs.gov'},
    ]);
  });

  test('stores search terms the app can find in either language', () {
    final terms = ArticleCodec.toDoc(volcano())['searchTerms'] as List;
    for (final typed in ['volcano', 'Why do volcanoes erupt?', 'núi lửa', 'lava']) {
      final query = SearchQuery.parse(typed);
      expect(query.terms.any(terms.contains), isTrue, reason: typed);
    }
  });

  test('Vietnamese is an overlay that keeps list positions', () {
    final vi = (ArticleCodec.toDoc(volcano())['i18n'] as Map)['vi'] as Map;
    expect(vi['title'], 'Núi lửa');
    expect(vi['sections'], [
      {'heading': 'Vì sao phun trào', 'body': 'Magma nổi lên vì nhẹ hơn.'},
    ]);
    expect((vi['hero'] as Map)['labels'], [
      {'text': 'Miệng núi lửa'},
    ]);
    expect(vi.containsKey('juniorSummary'), isFalse);
  });

  test('an English-only article has no i18n field', () {
    final doc = ArticleCodec.toDoc(const ArticleDraft(id: 'x', title: T(en: 'X')));
    expect(doc.containsKey('i18n'), isFalse);
    expect(doc.containsKey('hero'), isFalse);
  });

  group('the app reads what the portal writes', () {
    late FakeFirebaseFirestore db;
    setUp(() async {
      db = FakeFirebaseFirestore();
      await db.collection('articles').doc('volcanoes').set(ArticleCodec.toDoc(volcano()));
    });

    test('in English', () async {
      final a = (await EncyclopediaRemoteDataSource(db).getArticle('volcanoes')).toEntity();
      expect(a.title, 'Volcanoes');
      expect(a.sections.first.juniorBody, 'Hot rock pushes up.');
      expect(a.hero!.labels.map((l) => l.text), ['Crater', 'Magma chamber']);
      expect(a.hero!.labels.last.detail, 'Hot rock');
      expect(a.glossary.single.term, 'magma');
      expect(a.creditLine, 'Text © 2026 Pocket');
    });

    test('in Vietnamese only once title, summary and every section are translated', () async {
      var a = (await EncyclopediaRemoteDataSource(db, language: 'vi').getArticle('volcanoes')).toEntity();
      expect(a.title, 'Volcanoes', reason: 'section 2 is not translated yet');
      expect(a.missingLanguage, 'vi');

      final translated = volcano().copyWith(sections: [
        volcano().sections[0],
        const SectionDraft(heading: T(en: 'Kinds', vi: 'Các loại'), body: T(en: 'Shield and cone.', vi: 'Hình khiên và hình nón.')),
      ]);
      await db.collection('articles').doc('volcanoes').set(ArticleCodec.toDoc(translated));
      a = (await EncyclopediaRemoteDataSource(db, language: 'vi').getArticle('volcanoes')).toEntity();
      expect(a.missingLanguage, isNull);
      expect(a.title, 'Núi lửa');
      expect(a.sections[0].heading, 'Vì sao phun trào');
      // Optional parts still fall back string by string.
      expect(a.sections[0].juniorBody, 'Hot rock pushes up.');
      expect(a.sections[1].heading, 'Các loại');
      expect(a.hero!.labels.map((l) => l.text), ['Miệng núi lửa', 'Magma chamber']);
      expect(a.hero!.imageUrl, 'https://example.com/v.png');
      expect(a.keyFacts.single.label, 'Đang hoạt động');
      expect(a.keyFacts.single.value, 'About 1,350');
      expect(a.creditLine, 'Nội dung © 2026 Pocket');
    });

    test('blocks, citations, kind and subtitle reach the app in both languages', () async {
      final rich = volcano().copyWith(
        contentType: 'place',
        subtitle: const T(en: 'Mountains that breathe fire', vi: 'Những ngọn núi thở ra lửa'),
        sources: const [SourceRef(title: 'USGS', url: 'https://usgs.gov', id: 'usgs'), SourceRef(title: 'NASA', id: 'nasa')],
        sections: [
          SectionDraft(
            heading: const T(en: 'Why they erupt', vi: 'Vì sao phun trào'),
            body: const T(en: 'Magma rises [^usgs] because it is lighter [^nasa].', vi: 'Magma nổi lên [^usgs] vì nhẹ hơn.'),
            blocks: const [
              BlockDraft(id: 's1-b1', type: 'callout', tone: 'tip', text: T(en: 'Never climb an active volcano.', vi: 'Đừng leo núi lửa đang hoạt động.')),
              BlockDraft(id: 's1-b2', type: 'table', title: T(en: 'Big ones'), lines: T(
                en: 'Name | Height\nEtna | 3,357 m\nFuji | 3,776 m',
                vi: 'Tên | Độ cao\nEtna | 3.357 m\nPhú Sĩ | 3.776 m',
              )),
              BlockDraft(id: 's1-b3', type: 'timeline', lines: T(en: '79 CE | Vesuvius buries Pompeii\n1883 | Krakatoa | Heard 4,800 km away')),
              BlockDraft(id: 's1-b4', type: 'list', ordered: true, lines: T(en: 'Magma rises\nPressure builds\nEruption', vi: 'Magma dâng lên\nÁp suất tăng\nPhun trào')),
              BlockDraft(id: 's1-b5', type: 'infobox', title: T(en: 'At a glance'), lines: T(en: 'Highest: Ojos del Salado\nMost active: Kīlauea')),
              BlockDraft(id: 's1-b6', type: 'quote', text: T(en: 'The mountain roared.'), attribution: T(en: 'A visitor, 1883')),
            ],
          ),
          const SectionDraft(heading: T(en: 'Kinds', vi: 'Các loại'), body: T(en: 'Shield and cone.', vi: 'Hình khiên và hình nón.')),
        ],
      );
      await db.collection('articles').doc('volcanoes').set(ArticleCodec.toDoc(rich));
      final en = (await EncyclopediaRemoteDataSource(db).getArticle('volcanoes')).toEntity();
      expect(en.contentType.wire, 'place');
      expect(en.subtitle, 'Mountains that breathe fire');
      final s = en.sections.first;
      expect(s.body, 'Magma rises because it is lighter.');
      expect([for (final c in s.citations) (c.offset, c.sourceIndex)], [(11, 0), (33, 1)]);
      expect(s.blocks.map((b) => b.runtimeType.toString()),
          ['CalloutBlock', 'TableBlock', 'TimelineBlock', 'ListBlock', 'InfoboxBlock', 'QuoteBlock']);
      final table = s.blocks[1] as dynamic;
      expect(table.columns, ['Name', 'Height']);
      expect(table.rows, [['Etna', '3,357 m'], ['Fuji', '3,776 m']]);
      expect((s.blocks[2] as dynamic).items.last.text, 'Heard 4,800 km away');

      final vi = (await EncyclopediaRemoteDataSource(db, language: 'vi').getArticle('volcanoes')).toEntity();
      expect(vi.subtitle, 'Những ngọn núi thở ra lửa');
      expect(vi.sections.first.body, 'Magma nổi lên vì nhẹ hơn.');
      expect(vi.sections.first.citations.single.sourceIndex, 0);
      expect((vi.sections.first.blocks[0] as dynamic).text, 'Đừng leo núi lửa đang hoạt động.');
      expect((vi.sections.first.blocks[1] as dynamic).rows.last, ['Phú Sĩ', '3.776 m']);
      expect((vi.sections.first.blocks[3] as dynamic).items, ['Magma dâng lên', 'Áp suất tăng', 'Phun trào']);
      // Untranslated block text stays English.
      expect((vi.sections.first.blocks[5] as dynamic).text, 'The mountain roared.');

      // And the portal reads back what it wrote.
      final back = ArticleCodec.fromDoc('volcanoes', ArticleCodec.toDoc(rich));
      expect(back.sections.first.blocks, rich.sections.first.blocks);
      expect(back.contentType, 'place');
      expect(back.sources.first.id, 'usgs');
    });
  });

  test('Timeline dates and Map places reach the app, labels in both languages', () async {
    final db = FakeFirebaseFirestore();
    final pyramid = volcano().copyWith(
      id: 'great-pyramid',
      whenStart: -2560,
      whenEnd: -2540,
      whenLabel: const T(en: 'About 2560 BCE', vi: 'Khoảng năm 2560 TCN'),
      lat: 29.979234,
      lng: 31.134202,
      placeLabel: const T(en: 'Giza, Egypt', vi: 'Giza, Ai Cập'),
    );
    final doc = ArticleCodec.toDoc(pyramid);
    expect(doc['when'], {'start': -2560, 'end': -2540, 'label': 'About 2560 BCE'});
    expect(doc['place'], {'lat': 29.9792, 'lng': 31.1342, 'label': 'Giza, Egypt'});
    final back = ArticleCodec.fromDoc('great-pyramid', doc);
    expect((back.whenStart, back.whenEnd, back.whenLabel.vi), (-2560, -2540, 'Khoảng năm 2560 TCN'));
    expect((back.lat, back.lng, back.placeLabel.vi), (29.9792, 31.1342, 'Giza, Ai Cập'));

    await db.collection('articles').doc('great-pyramid').set(doc);
    final en = (await EncyclopediaRemoteDataSource(db).getArticle('great-pyramid')).toEntity();
    expect(en.when!.start, -2560);
    expect(en.when!.end, -2540);
    expect(en.when!.label, 'About 2560 BCE');
    expect(en.place!.lat, 29.9792);
    expect(en.place!.label, 'Giza, Egypt');
    final dated = await EncyclopediaRemoteDataSource(db).getDatedArticles();
    expect(dated.map((m) => m.id), ['great-pyramid']);
    final placed = await EncyclopediaRemoteDataSource(db).getPlacedArticles();
    expect(placed.map((m) => m.id), ['great-pyramid']);

    // No date or place: nothing written, and the article stays off both pages.
    final plain = ArticleCodec.toDoc(volcano());
    expect(plain.containsKey('when'), isFalse);
    expect(plain.containsKey('place'), isFalse);
  });

  test('typed links reach the app from both sides', () async {
    final db = FakeFirebaseFirestore();
    final pyramid = volcano().copyWith(
      id: 'great-pyramid',
      connections: const [
        ConnectionDraft(type: 'createdBy', articleId: 'ancient-egypt'),
        ConnectionDraft(type: 'createdBy', articleId: 'ancient-egypt'),
        ConnectionDraft(type: 'partOf', articleId: 'great-pyramid'),
        ConnectionDraft(type: 'locatedIn', articleId: 'giza'),
      ],
    );
    final doc = ArticleCodec.toDoc(pyramid);
    expect(doc['connections'], [
      {'type': 'createdBy', 'articleId': 'ancient-egypt'},
      {'type': 'locatedIn', 'articleId': 'giza'},
    ]);
    expect(doc['connectionIds'], ['ancient-egypt', 'giza']);
    expect(ArticleCodec.fromDoc('great-pyramid', doc).connections, hasLength(2));
    expect(ArticleCodec.toDoc(volcano()).containsKey('connectionIds'), isFalse);

    await db.collection('articles').doc('great-pyramid').set(doc);
    final app = (await EncyclopediaRemoteDataSource(db).getArticle('great-pyramid')).toEntity();
    expect([for (final c in app.connections) '${c.type.wire}:${c.articleId}'], ['createdBy:ancient-egypt', 'locatedIn:giza']);
    final pointing = await EncyclopediaRemoteDataSource(db).getArticlesConnectedTo('giza');
    expect(pointing.map((m) => m.id), ['great-pyramid']);
  });

  test('re-saving an imported article changes nothing readers see', () {
    final imported = jsonDecode(File('test/fixtures/imported_articles.json').readAsStringSync())
        as Map<String, dynamic>;
    for (final MapEntry(:key, :value) in imported.entries) {
      final original = Map<String, dynamic>.from(value as Map);
      final saved = ArticleCodec.toDoc(ArticleCodec.fromDoc(key, original));
      for (final field in ['publishedAt', 'reviewedAt', 'reviewedBy', 'updatedAt', 'updatedBy']) {
        saved.remove(field);
      }
      expect(jsonDecode(jsonEncode(saved)), _withoutDefaults(original), reason: key);
    }
  });
}

/// The importer leaves out empty lists the portal always writes.
Map<String, dynamic> _withoutDefaults(Map<String, dynamic> m) => {
      'keyFacts': <Object?>[],
      'glossary': <Object?>[],
      'relatedIds': <Object?>[],
      'sources': <Object?>[],
      ...m,
    };
