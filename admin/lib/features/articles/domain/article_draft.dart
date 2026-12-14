import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/model/content_status.dart';
import '../../../core/model/localized_text.dart';

part 'article_draft.freezed.dart';

/// An article as the portal edits it: every reader-facing string in English
/// and Vietnamese side by side. [ArticleCodec] converts to and from the
/// Firestore shape the app reads.
@freezed
abstract class ArticleDraft with _$ArticleDraft {
  const ArticleDraft._();

  const factory ArticleDraft({
    required String id,
    @Default('') String categoryId,
    @Default(ContentStatus.draft) ContentStatus status,
    @Default(LocalizedText.empty) LocalizedText title,
    @Default(LocalizedText.empty) LocalizedText summary,
    @Default(LocalizedText.empty) LocalizedText juniorSummary,
    /// article, person, place, event, concept, organization or species.
    @Default('article') String contentType,
    /// One line under the title ("Built about 4,500 years ago in Egypt").
    @Default(LocalizedText.empty) LocalizedText subtitle,
    @Default(3) int readingMinutes,
    @Default(HeroDraft()) HeroDraft hero,
    @Default([]) List<SectionDraft> sections,
    @Default([]) List<KeyFactDraft> keyFacts,
    @Default([]) List<GlossaryDraft> glossary,
    @Default([]) List<String> relatedIds,

    /// Typed links (app: How it connects). The other article shows the
    /// inverse, so set each link once.
    @Default([]) List<ConnectionDraft> connections,
    @Default([]) List<SourceRef> sources,
    /// Extra search words beyond the title (the title's words are added
    /// automatically when saving).
    @Default([]) List<String> keywords,
    @Default(LocalizedText.empty) LocalizedText creditLine,

    /// Timeline: years, negative for BCE; the label is optional wording
    /// ("About 2560 BCE") shown instead of the years.
    int? whenStart,
    int? whenEnd,
    @Default(LocalizedText.empty) LocalizedText whenLabel,

    /// Map: degrees; the label names the place ("Giza, Egypt").
    double? lat,
    double? lng,
    @Default(LocalizedText.empty) LocalizedText placeLabel,
    String? sourceId,
    /// Set by the content-package importer; re-importing overwrites edits.
    String? packageId,
    Timestamp? publishedAt,
    Timestamp? reviewedAt,
    String? reviewedBy,
    Timestamp? updatedAt,
    String? updatedBy,
    /// Languages under `i18n` other than Vietnamese, kept unchanged.
    @Default({}) Map<String, dynamic> otherI18n,
    /// Fields the portal doesn't edit, kept unchanged.
    @Default({}) Map<String, dynamic> passthrough,
  }) = _ArticleDraft;

  bool get isPublished => status == ContentStatus.published;
  bool get isReviewed => reviewedAt != null;

  /// The parts readers see; used to tell whether a save changes content.
  ArticleDraft get contentOnly => copyWith(
        status: ContentStatus.draft,
        publishedAt: null,
        reviewedAt: null,
        reviewedBy: null,
        updatedAt: null,
        updatedBy: null,
      );
}

@freezed
abstract class HeroDraft with _$HeroDraft {
  const HeroDraft._();

  const factory HeroDraft({
    String? imageUrl,
    @Default(LocalizedText.empty) LocalizedText altText,
    @Default(LocalizedText.empty) LocalizedText credit,
    @Default([]) List<LabelDraft> labels,
  }) = _HeroDraft;

  bool get isEmpty =>
      (imageUrl ?? '').isEmpty && altText.isEmpty && credit.isEmpty && labels.isEmpty;
}

/// A tappable label on the hero picture; [x] and [y] are 0–1 from top-left.
@freezed
abstract class LabelDraft with _$LabelDraft {
  const factory LabelDraft({
    @Default(LocalizedText.empty) LocalizedText text,
    @Default(0.5) double x,
    @Default(0.5) double y,
    @Default(LocalizedText.empty) LocalizedText detail,
  }) = _LabelDraft;
}

@freezed
abstract class SectionDraft with _$SectionDraft {
  const factory SectionDraft({
    @Default(LocalizedText.empty) LocalizedText heading,
    @Default(LocalizedText.empty) LocalizedText body,
    /// Simpler text for younger readers (optional).
    @Default(LocalizedText.empty) LocalizedText juniorBody,
    /// Quotes, lists, tables … shown after the text (see block_codec.dart).
    @Default([]) List<BlockDraft> blocks,
  }) = _SectionDraft;
}

/// Block types the app renders (lib/features/encyclopedia/domain/entities/
/// article_blocks.dart in the app).
const blockTypes = {
  'callout': 'Callout',
  'quote': 'Quote',
  'list': 'List',
  'infobox': 'Infobox',
  'table': 'Table',
  'timeline': 'Timeline',
};

/// One structured block, edited as a few fields. Lists, infoboxes, tables
/// and timelines are typed one item per line (see block_codec.dart).
@freezed
abstract class BlockDraft with _$BlockDraft {
  const factory BlockDraft({
    @Default('') String id,
    @Default('callout') String type,
    /// Callout tone: info, tip or warning.
    @Default('info') String tone,
    /// Numbered list instead of bullets.
    @Default(false) bool ordered,
    /// Callout or infobox title, table caption.
    @Default(LocalizedText.empty) LocalizedText title,
    /// Quote or callout text.
    @Default(LocalizedText.empty) LocalizedText text,
    /// Who said the quote.
    @Default(LocalizedText.empty) LocalizedText attribution,
    /// Items, one per line.
    @Default(LocalizedText.empty) LocalizedText lines,
  }) = _BlockDraft;
}

@freezed
abstract class KeyFactDraft with _$KeyFactDraft {
  const factory KeyFactDraft({
    @Default(LocalizedText.empty) LocalizedText label,
    @Default(LocalizedText.empty) LocalizedText value,
  }) = _KeyFactDraft;
}

@freezed
abstract class GlossaryDraft with _$GlossaryDraft {
  const factory GlossaryDraft({
    @Default(LocalizedText.empty) LocalizedText term,
    @Default(LocalizedText.empty) LocalizedText definition,
  }) = _GlossaryDraft;
}

@freezed
abstract class SourceRef with _$SourceRef {
  const factory SourceRef({
    @Default('') String title,
    @Default('') String url,
    /// What `[^id]` citation markers in the text point to (optional).
    @Default('') String id,
  }) = _SourceRef;
}

/// Kinds of link, with the wording editors see (the app has its own).
const connectionTypes = {
  'partOf': 'Part of',
  'includes': 'Includes',
  'causes': 'Led to',
  'causedBy': 'Caused by',
  'influenced': 'Influenced',
  'influencedBy': 'Influenced by',
  'createdBy': 'Made by',
  'created': 'Made',
  'locatedIn': 'Found in',
  'locationOf': 'Home to',
  'relatedTo': 'Linked to',
};

/// One typed link to another article.
@freezed
abstract class ConnectionDraft with _$ConnectionDraft {
  const factory ConnectionDraft({required String type, required String articleId}) = _ConnectionDraft;
}
