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

    test('in Vietnamese, falling back to English string by string', () async {
      final a = (await EncyclopediaRemoteDataSource(db, language: 'vi').getArticle('volcanoes'))
          .toEntity();
      expect(a.title, 'Núi lửa');
      expect(a.sections[0].heading, 'Vì sao phun trào');
      expect(a.sections[0].juniorBody, 'Hot rock pushes up.');
      expect(a.sections[1].heading, 'Kinds');
      expect(a.hero!.labels.map((l) => l.text), ['Miệng núi lửa', 'Magma chamber']);
      expect(a.hero!.imageUrl, 'https://example.com/v.png');
      expect(a.keyFacts.single.label, 'Đang hoạt động');
      expect(a.keyFacts.single.value, 'About 1,350');
      expect(a.creditLine, 'Nội dung © 2026 Pocket');
    });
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
