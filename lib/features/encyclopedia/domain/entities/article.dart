import 'package:freezed_annotation/freezed_annotation.dart';

import 'article_blocks.dart';
import 'reading_level.dart';
import 'connection.dart';
import 'when_where.dart';

export 'article_blocks.dart';
export 'connection.dart';
export 'when_where.dart';

part 'article.freezed.dart';

@freezed
abstract class Article with _$Article {
  const Article._();

  const factory Article({
    required String id,
    required String title,
    required String categoryId,
    required String summary,
    /// Simpler summary for younger readers; falls back to [summary].
    String? juniorSummary,
    @Default(ContentType.article) ContentType contentType,
    /// One line under the title.
    String? subtitle,
    /// The language the reader asked for when this article isn't written in
    /// it yet (the text shown is English); null otherwise.
    String? missingLanguage,
    @Default(3) int readingMinutes,
    Illustration? hero,
    @Default([]) List<ArticleSection> sections,
    @Default([]) List<KeyFact> keyFacts,
    @Default([]) List<String> relatedIds,
    @Default([]) List<Source> sources,
    @Default([]) List<GlossaryTerm> glossary,
    DateTime? publishedAt,
    DateTime? reviewedAt,
    DateTime? updatedAt,
    String? reviewedBy,
    /// Credit shown under the article, e.g. "Text © 2026 Publisher".
    String? creditLine,
    /// Content source id; details are on the About screen.
    String? sourceId,

    /// When it happened or lived (Timeline).
    ArticleWhen? when,

    /// Where it is (Map).
    ArticlePlace? place,

    /// Typed links set on this article (How it connects).
    @Default([]) List<ArticleConnection> connections,
  }) = _Article;

  bool get isReviewed => reviewedAt != null;

  /// True when any younger-reader text exists, so the level switch is useful.
  bool get hasJuniorText =>
      (juniorSummary?.isNotEmpty ?? false) ||
      sections.any((s) => s.juniorBody?.isNotEmpty ?? false);

  String summaryFor(ReadingLevel level) =>
      level == ReadingLevel.junior && (juniorSummary?.isNotEmpty ?? false)
          ? juniorSummary!
          : summary;
}

/// An image with optional tappable labels ("explore by image").
@freezed
abstract class Illustration with _$Illustration {
  const factory Illustration({
    String? imageUrl,
    required String altText,
    String? credit,
    @Default([]) List<ImageLabel> labels,
  }) = _Illustration;
}

/// A hotspot on an [Illustration]. [x] and [y] are fractions (0–1) of the
/// image width and height, so they survive any rendering size.
@freezed
abstract class ImageLabel with _$ImageLabel {
  const factory ImageLabel({
    required String text,
    required double x,
    required double y,
    String? detail,
  }) = _ImageLabel;
}

@freezed
abstract class ArticleSection with _$ArticleSection {
  const ArticleSection._();

  const factory ArticleSection({
    required String heading,
    required String body,
    /// Simpler text for younger readers; falls back to [body].
    String? juniorBody,
    /// Numbered source markers in [body] / [juniorBody].
    @Default([]) List<Citation> citations,
    @Default([]) List<Citation> juniorCitations,
    /// Quotes, lists, tables, callouts, infoboxes and timelines after the text.
    @Default([]) List<ArticleBlock> blocks,
  }) = _ArticleSection;

  bool _junior(ReadingLevel level) =>
      level == ReadingLevel.junior && (juniorBody?.isNotEmpty ?? false);

  String bodyFor(ReadingLevel level) => _junior(level) ? juniorBody! : body;

  List<Citation> citationsFor(ReadingLevel level) =>
      _junior(level) ? juniorCitations : citations;
}

/// A word explained when tapped in the article text.
@freezed
abstract class GlossaryTerm with _$GlossaryTerm {
  const factory GlossaryTerm({
    required String term,
    required String definition,
  }) = _GlossaryTerm;
}

@freezed
abstract class KeyFact with _$KeyFact {
  const factory KeyFact({
    required String label,
    required String value,
  }) = _KeyFact;
}

@freezed
abstract class Source with _$Source {
  const factory Source({
    required String title,
    String? url,
    String? id,
  }) = _Source;
}
