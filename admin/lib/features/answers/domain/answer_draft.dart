import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../core/model/content_status.dart';
import '../../../core/model/localized_text.dart';
import '../../../core/model/search_terms.dart';

/// A short answer shown at the top of the app's Search for a question
/// (`answers/{id}`).
@immutable
class AnswerDraft {
  const AnswerDraft({
    required this.id,
    this.question = LocalizedText.empty,
    this.answer = LocalizedText.empty,
    this.juniorAnswer = LocalizedText.empty,
    this.articleId,
    this.keywords = const [],
    this.status = ContentStatus.draft,
    this.order = 0,
    this.publishedAt,
    this.updatedAt,
    this.updatedBy,
    this.otherI18n = const {},
    this.passthrough = const {},
  });

  static const maxAnswerLength = 400;

  final String id;
  final LocalizedText question;
  final LocalizedText answer;
  final LocalizedText juniorAnswer;
  final String? articleId;

  /// Extra words readers might type ("eruption", "lava").
  final List<String> keywords;
  final ContentStatus status;
  final int order;
  final Timestamp? publishedAt;
  final Timestamp? updatedAt;
  final String? updatedBy;
  final Map<String, dynamic> otherI18n;
  final Map<String, dynamic> passthrough;

  /// What the app matches searches against: both questions plus keywords.
  List<String> get searchTerms =>
      searchTermsFor([question.enValue, question.viValue, ...keywords]);

  AnswerDraft copyWith({
    String? id,
    LocalizedText? question,
    LocalizedText? answer,
    LocalizedText? juniorAnswer,
    String? articleId,
    List<String>? keywords,
    ContentStatus? status,
    int? order,
    Timestamp? publishedAt,
  }) =>
      AnswerDraft(
        id: id ?? this.id,
        question: question ?? this.question,
        answer: answer ?? this.answer,
        juniorAnswer: juniorAnswer ?? this.juniorAnswer,
        articleId: articleId ?? this.articleId,
        keywords: keywords ?? this.keywords,
        status: status ?? this.status,
        order: order ?? this.order,
        publishedAt: publishedAt ?? this.publishedAt,
        updatedAt: updatedAt,
        updatedBy: updatedBy,
        otherI18n: otherI18n,
        passthrough: passthrough,
      );

  @override
  bool operator ==(Object other) =>
      other is AnswerDraft &&
      other.id == id &&
      other.question == question &&
      other.answer == answer &&
      other.juniorAnswer == juniorAnswer &&
      other.articleId == articleId &&
      listEquals(other.keywords, keywords) &&
      other.status == status &&
      other.order == order;

  @override
  int get hashCode =>
      Object.hash(id, question, answer, juniorAnswer, articleId, Object.hashAll(keywords), status, order);
}
