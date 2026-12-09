import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firestore/doc_codec.dart';
import '../../../core/model/content_status.dart';
import '../../../core/model/localized_text.dart';
import '../../../core/model/search_terms.dart';
import '../domain/article_draft.dart';

/// Converts between [ArticleDraft] and an `articles/{id}` document. The
/// output must parse with the app's `ArticleModel` (see the contract tests).
abstract final class ArticleCodec {
  static const _known = {
    'title', 'categoryId', 'status', 'summary', 'juniorSummary', 'readingMinutes',
    'hero', 'sections', 'keyFacts', 'glossary', 'relatedIds', 'sources',
    'searchTerms', 'creditLine', 'sourceId', 'packageId', 'publishedAt',
    'reviewedAt', 'reviewedBy', 'updatedAt', 'updatedBy', 'i18n',
  };

  static ArticleDraft fromDoc(String id, Map<String, dynamic> data) {
    final vi = viOf(data);
    final heroEn = asMap(data['hero']);
    final heroVi = asMap(vi['hero']);
    final title = textAt(data, vi, 'title');
    final titleTerms = searchTermsFor([title.en, title.vi]).toSet();
    return ArticleDraft(
      id: id,
      categoryId: str(data['categoryId']),
      status: ContentStatus.parse(data['status']),
      title: title,
      summary: textAt(data, vi, 'summary'),
      juniorSummary: textAt(data, vi, 'juniorSummary'),
      readingMinutes: intOr(data['readingMinutes'], 3),
      hero: HeroDraft(
        imageUrl: str(heroEn['imageUrl']).isEmpty ? null : str(heroEn['imageUrl']),
        altText: textAt(heroEn, heroVi, 'altText'),
        credit: textAt(heroEn, heroVi, 'credit'),
        labels: [
          for (final (e, v) in pairs(heroEn['labels'], heroVi['labels']))
            LabelDraft(
              text: textAt(e, v, 'text'),
              x: doubleOr(e['x'], 0.5),
              y: doubleOr(e['y'], 0.5),
              detail: textAt(e, v, 'detail'),
            ),
        ],
      ),
      sections: [
        for (final (e, v) in pairs(data['sections'], vi['sections']))
          SectionDraft(
            heading: textAt(e, v, 'heading'),
            body: textAt(e, v, 'body'),
            juniorBody: textAt(e, v, 'juniorBody'),
          ),
      ],
      keyFacts: [
        for (final (e, v) in pairs(data['keyFacts'], vi['keyFacts']))
          KeyFactDraft(label: textAt(e, v, 'label'), value: textAt(e, v, 'value')),
      ],
      glossary: [
        for (final (e, v) in pairs(data['glossary'], vi['glossary']))
          GlossaryDraft(term: textAt(e, v, 'term'), definition: textAt(e, v, 'definition')),
      ],
      relatedIds: asStrings(data['relatedIds']),
      sources: [
        for (final s in asList(data['sources']))
          SourceRef(title: str(asMap(s)['title']), url: str(asMap(s)['url'])),
      ],
      keywords: [
        for (final t in asStrings(data['searchTerms']))
          if (!titleTerms.contains(t)) t,
      ],
      creditLine: textAt(data, vi, 'creditLine'),
      sourceId: str(data['sourceId']).isEmpty ? null : str(data['sourceId']),
      packageId: str(data['packageId']).isEmpty ? null : str(data['packageId']),
      publishedAt: data['publishedAt'] is Timestamp ? data['publishedAt'] as Timestamp : null,
      reviewedAt: data['reviewedAt'] is Timestamp ? data['reviewedAt'] as Timestamp : null,
      reviewedBy: data['reviewedBy'] as String?,
      updatedAt: data['updatedAt'] is Timestamp ? data['updatedAt'] as Timestamp : null,
      updatedBy: data['updatedBy'] as String?,
      otherI18n: otherLanguages(data),
      passthrough: Map.of(data)..removeWhere((k, _) => _known.contains(k)),
    );
  }

  /// Search terms stored with the article: words of both titles plus the
  /// extra keywords.
  static List<String> searchTerms(ArticleDraft a) =>
      searchTermsFor([a.title.en, a.title.vi, ...a.keywords]);

  /// The full document. Timestamps are written as held in [a]; the
  /// repository replaces `updatedAt` (and `publishedAt` on first publish)
  /// with server timestamps.
  static Map<String, dynamic> toDoc(ArticleDraft a) {
    String? opt(LocalizedText t) => t.enValue.isEmpty ? null : t.enValue;
    final hero = a.hero;
    final heroEn = hero.isEmpty
        ? null
        : <String, dynamic>{
            'altText': '',
            ...compact({
              'imageUrl': hero.imageUrl,
              'altText': hero.altText.enValue,
              'credit': opt(hero.credit),
            }),
            'labels': [
              for (final l in hero.labels)
                {
                  'text': l.text.enValue,
                  'x': double.parse(l.x.clamp(0.0, 1.0).toStringAsFixed(3)),
                  'y': double.parse(l.y.clamp(0.0, 1.0).toStringAsFixed(3)),
                  'detail': ?opt(l.detail),
                },
            ],
          };

    final viOverlay = <String, dynamic>{
      'title': a.title.vi,
      'summary': a.summary.vi,
      'juniorSummary': a.juniorSummary.vi,
      'creditLine': a.creditLine.vi,
      if (!hero.isEmpty)
        'hero': {
          'altText': hero.altText.vi,
          'credit': hero.credit.vi,
          'labels': [for (final l in hero.labels) {'text': l.text.vi, 'detail': l.detail.vi}],
        },
      'sections': [
        for (final s in a.sections)
          {'heading': s.heading.vi, 'body': s.body.vi, 'juniorBody': s.juniorBody.vi},
      ],
      'keyFacts': [for (final f in a.keyFacts) {'label': f.label.vi, 'value': f.value.vi}],
      'glossary': [
        for (final g in a.glossary) {'term': g.term.vi, 'definition': g.definition.vi},
      ],
    };

    return {
      ...a.passthrough,
      ...compact({
        'title': a.title.enValue,
        'categoryId': a.categoryId,
        'status': a.status.name,
        'summary': a.summary.enValue,
        'juniorSummary': opt(a.juniorSummary),
        'creditLine': opt(a.creditLine),
        'sourceId': a.sourceId,
        'packageId': a.packageId,
      }),
      'readingMinutes': a.readingMinutes,
      'hero': ?heroEn,
      'sections': [
        for (final s in a.sections)
          {
            'heading': s.heading.enValue,
            'body': s.body.enValue,
            'juniorBody': ?opt(s.juniorBody),
          },
      ],
      'keyFacts': [
        for (final f in a.keyFacts) {'label': f.label.enValue, 'value': f.value.enValue},
      ],
      'glossary': [
        for (final g in a.glossary)
          if (g.term.enValue.isNotEmpty)
            {'term': g.term.enValue, 'definition': g.definition.enValue},
      ],
      'relatedIds': [for (final r in a.relatedIds) if (r != a.id) r],
      'sources': [
        for (final s in a.sources)
          if (s.title.trim().isNotEmpty)
            {'title': s.title.trim(), if (s.url.trim().isNotEmpty) 'url': s.url.trim()},
      ],
      'searchTerms': searchTerms(a),
      'publishedAt': a.publishedAt,
      'reviewedAt': a.reviewedAt,
      'reviewedBy': a.reviewedBy,
      'updatedAt': a.updatedAt,
      'updatedBy': a.updatedBy,
      'i18n': ?i18nField(viOverlay, a.otherI18n),
    };
  }
}
