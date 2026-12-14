import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firestore/doc_codec.dart';
import '../../../core/model/content_status.dart';
import '../../../core/model/localized_text.dart';
import '../../../core/model/search_terms.dart';
import '../domain/article_draft.dart';
import 'block_codec.dart';

/// Converts between [ArticleDraft] and an `articles/{id}` document. The
/// output must parse with the app's `ArticleModel` (see the contract tests).
abstract final class ArticleCodec {
  static const _known = {
    'title', 'categoryId', 'status', 'summary', 'juniorSummary', 'readingMinutes',
    'contentType', 'subtitle', 'when', 'place',
    'hero', 'sections', 'keyFacts', 'glossary', 'relatedIds', 'connections', 'connectionIds', 'sources',
    'searchTerms', 'creditLine', 'sourceId', 'packageId', 'publishedAt',
    'reviewedAt', 'reviewedBy', 'updatedAt', 'updatedBy', 'i18n',
  };

  static ArticleDraft fromDoc(String id, Map<String, dynamic> data) {
    final vi = viOf(data);
    final heroEn = asMap(data['hero']);
    final heroVi = asMap(vi['hero']);
    final whenEn = asMap(data['when']);
    final placeEn = asMap(data['place']);
    final title = textAt(data, vi, 'title');
    final titleTerms = searchTermsFor([title.en, title.vi]).toSet();
    return ArticleDraft(
      id: id,
      categoryId: str(data['categoryId']),
      status: ContentStatus.parse(data['status']),
      title: title,
      summary: textAt(data, vi, 'summary'),
      juniorSummary: textAt(data, vi, 'juniorSummary'),
      contentType: str(data['contentType']).isEmpty ? 'article' : str(data['contentType']),
      subtitle: textAt(data, vi, 'subtitle'),
      whenStart: whenEn['start'] is num ? (whenEn['start'] as num).toInt() : null,
      whenEnd: whenEn['end'] is num ? (whenEn['end'] as num).toInt() : null,
      whenLabel: textAt(whenEn, asMap(vi['when']), 'label'),
      lat: placeEn['lat'] is num ? (placeEn['lat'] as num).toDouble() : null,
      lng: placeEn['lng'] is num ? (placeEn['lng'] as num).toDouble() : null,
      placeLabel: textAt(placeEn, asMap(vi['place']), 'label'),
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
            blocks: [
              for (final (be, bv) in pairs(e['blocks'], v['blocks'])) BlockCodec.fromJson(be, bv),
            ],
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
      connections: [
        for (final c in (data['connections'] is List ? data['connections'] as List : const []))
          if (c is Map && connectionTypes.containsKey(c['type']) && c['articleId'] is String)
            ConnectionDraft(type: c['type'] as String, articleId: c['articleId'] as String),
      ],
      sources: [
        for (final s in asList(data['sources']))
          SourceRef(title: str(asMap(s)['title']), url: str(asMap(s)['url']), id: str(asMap(s)['id'])),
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
      'subtitle': a.subtitle.vi,
      'creditLine': a.creditLine.vi,
      if (a.whenStart != null) 'when': {'label': a.whenLabel.vi},
      if (a.lat != null && a.lng != null) 'place': {'label': a.placeLabel.vi},
      if (!hero.isEmpty)
        'hero': {
          'altText': hero.altText.vi,
          'credit': hero.credit.vi,
          'labels': [for (final l in hero.labels) {'text': l.text.vi, 'detail': l.detail.vi}],
        },
      'sections': [
        for (final s in a.sections)
          {
            'heading': s.heading.vi,
            'body': s.body.vi,
            'juniorBody': s.juniorBody.vi,
            if (s.blocks.isNotEmpty)
              'blocks': [for (final b in s.blocks) BlockCodec.toJson(b, 'vi') ?? const <String, dynamic>{}],
          },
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
        'subtitle': opt(a.subtitle),
        'contentType': a.contentType == 'article' ? null : a.contentType,
        'creditLine': opt(a.creditLine),
        'sourceId': a.sourceId,
        'packageId': a.packageId,
      }),
      'readingMinutes': a.readingMinutes,
      'hero': ?heroEn,
      if (a.whenStart case final start?)
        'when': {
          'start': start,
          if (a.whenEnd case final end? when end >= start) 'end': end,
          'label': ?opt(a.whenLabel),
        },
      if ((a.lat, a.lng) case (final lat?, final lng?))
        'place': {
          'lat': double.parse(lat.toStringAsFixed(4)),
          'lng': double.parse(lng.toStringAsFixed(4)),
          'label': ?opt(a.placeLabel),
        },
      'sections': [
        for (final s in a.sections)
          {
            'heading': s.heading.enValue,
            'body': s.body.enValue,
            'juniorBody': ?opt(s.juniorBody),
            if (s.blocks.isNotEmpty)
              'blocks': [for (final b in s.blocks) BlockCodec.toJson(b, 'en') ?? {'id': b.id, 'type': b.type}],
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
      if (cleanConnections(a).isNotEmpty) ...{
        'connections': [
          for (final c in cleanConnections(a)) {'type': c.type, 'articleId': c.articleId},
        ],
        // Lets the other article find the link (array-contains).
        'connectionIds': {for (final c in cleanConnections(a)) c.articleId}.toList(),
      },
      'sources': [
        for (final s in a.sources)
          if (s.title.trim().isNotEmpty)
            {
              'title': s.title.trim(),
              if (s.url.trim().isNotEmpty) 'url': s.url.trim(),
              if (s.id.trim().isNotEmpty) 'id': s.id.trim(),
            },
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

/// Links worth saving: known kinds, not to itself, each (kind, article) once.
List<ConnectionDraft> cleanConnections(ArticleDraft a) {
  final seen = <(String, String)>{};
  return [
    for (final c in a.connections)
      if (connectionTypes.containsKey(c.type) && c.articleId != a.id && c.articleId.isNotEmpty && seen.add((c.type, c.articleId)))
        c,
  ];
}
