import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../core/model/content_status.dart';
import '../../../core/model/localized_text.dart';

@immutable
class PathStepDraft {
  const PathStepDraft({required this.articleId, this.note = LocalizedText.empty});

  final String articleId;

  /// One sentence on why this step comes here.
  final LocalizedText note;

  PathStepDraft copyWith({LocalizedText? note}) =>
      PathStepDraft(articleId: articleId, note: note ?? this.note);

  @override
  bool operator ==(Object other) =>
      other is PathStepDraft && other.articleId == articleId && other.note == note;

  @override
  int get hashCode => Object.hash(articleId, note);
}

/// A learning path (`paths/{id}`): an ordered trail through articles.
@immutable
class PathDraft {
  const PathDraft({
    required this.id,
    this.title = LocalizedText.empty,
    this.description = LocalizedText.empty,
    this.categoryId,
    this.steps = const [],
    this.quizId,
    this.free = false,
    this.status = ContentStatus.draft,
    this.order = 0,
    this.publishedAt,
    this.updatedAt,
    this.updatedBy,
    this.otherI18n = const {},
    this.passthrough = const {},
  });

  static const minSteps = 2;
  static const maxSteps = 12;

  final String id;
  final LocalizedText title;
  final LocalizedText description;
  final String? categoryId;
  final List<PathStepDraft> steps;

  /// Offered at the end ("Test yourself").
  final String? quizId;
  final bool free;
  final ContentStatus status;
  final int order;
  final Timestamp? publishedAt;
  final Timestamp? updatedAt;
  final String? updatedBy;
  final Map<String, dynamic> otherI18n;
  final Map<String, dynamic> passthrough;

  PathDraft copyWith({
    String? id,
    LocalizedText? title,
    LocalizedText? description,
    String? categoryId,
    bool clearCategory = false,
    List<PathStepDraft>? steps,
    String? quizId,
    bool clearQuiz = false,
    bool? free,
    ContentStatus? status,
    int? order,
    Timestamp? publishedAt,
  }) =>
      PathDraft(
        id: id ?? this.id,
        title: title ?? this.title,
        description: description ?? this.description,
        categoryId: clearCategory ? null : categoryId ?? this.categoryId,
        steps: steps ?? this.steps,
        quizId: clearQuiz ? null : quizId ?? this.quizId,
        free: free ?? this.free,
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
      other is PathDraft &&
      other.id == id &&
      other.title == title &&
      other.description == description &&
      other.categoryId == categoryId &&
      listEquals(other.steps, steps) &&
      other.quizId == quizId &&
      other.free == free &&
      other.status == status &&
      other.order == order;

  @override
  int get hashCode => Object.hash(
      id, title, description, categoryId, Object.hashAll(steps), quizId, free, status, order);
}
