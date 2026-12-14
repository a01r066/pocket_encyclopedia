// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'article_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ArticleModel _$ArticleModelFromJson(
  Map<String, dynamic> json,
) => _ArticleModel(
  id: json['id'] as String,
  title: json['title'] as String,
  categoryId: json['categoryId'] as String,
  summary: json['summary'] as String? ?? '',
  juniorSummary: json['juniorSummary'] as String?,
  contentType: json['contentType'] as String? ?? 'article',
  subtitle: json['subtitle'] as String?,
  missingLanguage: json['missingLanguage'] as String?,
  status: json['status'] as String? ?? 'draft',
  readingMinutes: (json['readingMinutes'] as num?)?.toInt() ?? 3,
  hero: json['hero'] == null
      ? null
      : IllustrationModel.fromJson(json['hero'] as Map<String, dynamic>),
  sections:
      (json['sections'] as List<dynamic>?)
          ?.map((e) => ArticleSectionModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  keyFacts:
      (json['keyFacts'] as List<dynamic>?)
          ?.map((e) => KeyFactModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  relatedIds:
      (json['relatedIds'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
  sources:
      (json['sources'] as List<dynamic>?)
          ?.map((e) => SourceModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  glossary:
      (json['glossary'] as List<dynamic>?)
          ?.map((e) => GlossaryTermModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  searchTerms:
      (json['searchTerms'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
  publishedAt: const TimestampConverter().fromJson(json['publishedAt']),
  reviewedAt: const TimestampConverter().fromJson(json['reviewedAt']),
  updatedAt: const TimestampConverter().fromJson(json['updatedAt']),
  reviewedBy: json['reviewedBy'] as String?,
  creditLine: json['creditLine'] as String?,
  sourceId: json['sourceId'] as String?,
  when: json['when'] as Map<String, dynamic>?,
  place: json['place'] as Map<String, dynamic>?,
  connections:
      (json['connections'] as List<dynamic>?)
          ?.map((e) => e as Map<String, dynamic>)
          .toList() ??
      const [],
);

Map<String, dynamic> _$ArticleModelToJson(_ArticleModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'categoryId': instance.categoryId,
      'summary': instance.summary,
      'juniorSummary': ?instance.juniorSummary,
      'contentType': instance.contentType,
      'subtitle': ?instance.subtitle,
      'missingLanguage': ?instance.missingLanguage,
      'status': instance.status,
      'readingMinutes': instance.readingMinutes,
      'hero': ?instance.hero?.toJson(),
      'sections': instance.sections.map((e) => e.toJson()).toList(),
      'keyFacts': instance.keyFacts.map((e) => e.toJson()).toList(),
      'relatedIds': instance.relatedIds,
      'sources': instance.sources.map((e) => e.toJson()).toList(),
      'glossary': instance.glossary.map((e) => e.toJson()).toList(),
      'searchTerms': instance.searchTerms,
      'publishedAt': ?const TimestampConverter().toJson(instance.publishedAt),
      'reviewedAt': ?const TimestampConverter().toJson(instance.reviewedAt),
      'updatedAt': ?const TimestampConverter().toJson(instance.updatedAt),
      'reviewedBy': ?instance.reviewedBy,
      'creditLine': ?instance.creditLine,
      'sourceId': ?instance.sourceId,
      'when': ?instance.when,
      'place': ?instance.place,
      'connections': instance.connections,
    };

_IllustrationModel _$IllustrationModelFromJson(Map<String, dynamic> json) =>
    _IllustrationModel(
      imageUrl: json['imageUrl'] as String?,
      altText: json['altText'] as String? ?? '',
      credit: json['credit'] as String?,
      labels:
          (json['labels'] as List<dynamic>?)
              ?.map((e) => ImageLabelModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$IllustrationModelToJson(_IllustrationModel instance) =>
    <String, dynamic>{
      'imageUrl': ?instance.imageUrl,
      'altText': instance.altText,
      'credit': ?instance.credit,
      'labels': instance.labels.map((e) => e.toJson()).toList(),
    };

_ImageLabelModel _$ImageLabelModelFromJson(Map<String, dynamic> json) =>
    _ImageLabelModel(
      text: json['text'] as String,
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
      detail: json['detail'] as String?,
    );

Map<String, dynamic> _$ImageLabelModelToJson(_ImageLabelModel instance) =>
    <String, dynamic>{
      'text': instance.text,
      'x': instance.x,
      'y': instance.y,
      'detail': ?instance.detail,
    };

_ArticleSectionModel _$ArticleSectionModelFromJson(Map<String, dynamic> json) =>
    _ArticleSectionModel(
      heading: json['heading'] as String,
      body: json['body'] as String,
      juniorBody: json['juniorBody'] as String?,
      blocks: json['blocks'] as List<dynamic>? ?? const [],
    );

Map<String, dynamic> _$ArticleSectionModelToJson(
  _ArticleSectionModel instance,
) => <String, dynamic>{
  'heading': instance.heading,
  'body': instance.body,
  'juniorBody': ?instance.juniorBody,
  'blocks': instance.blocks,
};

_GlossaryTermModel _$GlossaryTermModelFromJson(Map<String, dynamic> json) =>
    _GlossaryTermModel(
      term: json['term'] as String,
      definition: json['definition'] as String,
    );

Map<String, dynamic> _$GlossaryTermModelToJson(_GlossaryTermModel instance) =>
    <String, dynamic>{'term': instance.term, 'definition': instance.definition};

_KeyFactModel _$KeyFactModelFromJson(Map<String, dynamic> json) =>
    _KeyFactModel(
      label: json['label'] as String,
      value: json['value'] as String,
    );

Map<String, dynamic> _$KeyFactModelToJson(_KeyFactModel instance) =>
    <String, dynamic>{'label': instance.label, 'value': instance.value};

_SourceModel _$SourceModelFromJson(Map<String, dynamic> json) => _SourceModel(
  title: json['title'] as String,
  url: json['url'] as String?,
  id: json['id'] as String?,
);

Map<String, dynamic> _$SourceModelToJson(_SourceModel instance) =>
    <String, dynamic>{
      'title': instance.title,
      'url': ?instance.url,
      'id': ?instance.id,
    };
