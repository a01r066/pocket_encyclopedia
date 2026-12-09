import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/firestore/converters.dart';
import '../../domain/entities/article.dart';

part 'article_model.freezed.dart';
part 'article_model.g.dart';

/// Publication state, written only by editorial tooling (never the app).
enum ArticleStatus {
  draft('draft'),
  published('published'),
  archived('archived');

  const ArticleStatus(this.wire);
  final String wire;

  static ArticleStatus fromWire(String? value) => ArticleStatus.values
      .firstWhere((e) => e.wire == value, orElse: () => ArticleStatus.draft);
}

@freezed
abstract class ArticleModel with _$ArticleModel {
  const ArticleModel._();

  const factory ArticleModel({
    required String id,
    required String title,
    required String categoryId,
    @Default('') String summary,
    String? juniorSummary,
    @Default('draft') String status,
    @Default(3) int readingMinutes,
    IllustrationModel? hero,
    @Default([]) List<ArticleSectionModel> sections,
    @Default([]) List<KeyFactModel> keyFacts,
    @Default([]) List<String> relatedIds,
    @Default([]) List<SourceModel> sources,
    @Default([]) List<GlossaryTermModel> glossary,
    /// Lower-case, singular keywords used by search (see SearchQuery).
    @Default([]) List<String> searchTerms,
    @TimestampConverter() DateTime? publishedAt,
    @TimestampConverter() DateTime? reviewedAt,
    String? reviewedBy,
    /// Who to credit for the text and pictures (from the content package).
    String? creditLine,
    /// `contentSources/{sourceId}` this article was imported from.
    String? sourceId,
  }) = _ArticleModel;

  factory ArticleModel.fromJson(Map<String, dynamic> json) =>
      _$ArticleModelFromJson(json);

  ArticleStatus get statusValue => ArticleStatus.fromWire(status);

  Article toEntity() => Article(
        id: id,
        title: title,
        categoryId: categoryId,
        summary: summary,
        juniorSummary: juniorSummary,
        readingMinutes: readingMinutes,
        hero: hero?.toEntity(),
        sections: [for (final s in sections) s.toEntity()],
        keyFacts: [for (final f in keyFacts) f.toEntity()],
        relatedIds: relatedIds,
        sources: [for (final s in sources) s.toEntity()],
        glossary: [
          for (final g in glossary)
            if (g.term.trim().isNotEmpty) g.toEntity(),
        ],
        publishedAt: publishedAt,
        reviewedAt: reviewedAt,
        reviewedBy: reviewedBy,
        creditLine: (creditLine?.trim().isEmpty ?? true) ? null : creditLine!.trim(),
        sourceId: sourceId,
      );
}

@freezed
abstract class IllustrationModel with _$IllustrationModel {
  const IllustrationModel._();

  const factory IllustrationModel({
    String? imageUrl,
    @Default('') String altText,
    String? credit,
    @Default([]) List<ImageLabelModel> labels,
  }) = _IllustrationModel;

  factory IllustrationModel.fromJson(Map<String, dynamic> json) =>
      _$IllustrationModelFromJson(json);

  Illustration toEntity() => Illustration(
        imageUrl: imageUrl,
        altText: altText,
        credit: credit,
        labels: [for (final l in labels) l.toEntity()],
      );
}

@freezed
abstract class ImageLabelModel with _$ImageLabelModel {
  const ImageLabelModel._();

  const factory ImageLabelModel({
    required String text,
    required double x,
    required double y,
    String? detail,
  }) = _ImageLabelModel;

  factory ImageLabelModel.fromJson(Map<String, dynamic> json) =>
      _$ImageLabelModelFromJson(json);

  ImageLabel toEntity() => ImageLabel(
        text: text,
        x: x.clamp(0.0, 1.0),
        y: y.clamp(0.0, 1.0),
        detail: detail,
      );
}

@freezed
abstract class ArticleSectionModel with _$ArticleSectionModel {
  const ArticleSectionModel._();

  const factory ArticleSectionModel({
    required String heading,
    required String body,
    String? juniorBody,
  }) = _ArticleSectionModel;

  factory ArticleSectionModel.fromJson(Map<String, dynamic> json) =>
      _$ArticleSectionModelFromJson(json);

  ArticleSection toEntity() =>
      ArticleSection(heading: heading, body: body, juniorBody: juniorBody);
}

@freezed
abstract class GlossaryTermModel with _$GlossaryTermModel {
  const GlossaryTermModel._();

  const factory GlossaryTermModel({
    required String term,
    required String definition,
  }) = _GlossaryTermModel;

  factory GlossaryTermModel.fromJson(Map<String, dynamic> json) =>
      _$GlossaryTermModelFromJson(json);

  GlossaryTerm toEntity() =>
      GlossaryTerm(term: term.trim(), definition: definition);
}

@freezed
abstract class KeyFactModel with _$KeyFactModel {
  const KeyFactModel._();

  const factory KeyFactModel({
    required String label,
    required String value,
  }) = _KeyFactModel;

  factory KeyFactModel.fromJson(Map<String, dynamic> json) =>
      _$KeyFactModelFromJson(json);

  KeyFact toEntity() => KeyFact(label: label, value: value);
}

@freezed
abstract class SourceModel with _$SourceModel {
  const SourceModel._();

  const factory SourceModel({
    required String title,
    String? url,
  }) = _SourceModel;

  factory SourceModel.fromJson(Map<String, dynamic> json) =>
      _$SourceModelFromJson(json);

  Source toEntity() => Source(title: title, url: url);
}
