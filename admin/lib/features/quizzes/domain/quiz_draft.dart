import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/model/content_status.dart';
import '../../../core/model/localized_text.dart';

part 'quiz_draft.freezed.dart';

@freezed
abstract class QuizDraft with _$QuizDraft {
  const factory QuizDraft({
    required String id,
    @Default(LocalizedText.empty) LocalizedText title,
    @Default(LocalizedText.empty) LocalizedText description,
    String? categoryId,
    @Default(ContentStatus.draft) ContentStatus status,
    @Default(0) int order,
    @Default([]) List<QuestionDraft> questions,
    String? packageId,
    Timestamp? publishedAt,
    Timestamp? updatedAt,
    String? updatedBy,
    @Default({}) Map<String, dynamic> otherI18n,
    @Default({}) Map<String, dynamic> passthrough,
  }) = _QuizDraft;
}

@freezed
abstract class QuestionDraft with _$QuestionDraft {
  const QuestionDraft._();

  const factory QuestionDraft({
    @Default(LocalizedText.empty) LocalizedText prompt,
    @Default([LocalizedText.empty, LocalizedText.empty]) List<LocalizedText> options,
    @Default(0) int correctIndex,
    @Default(LocalizedText.empty) LocalizedText explanation,
    /// The article that explains the answer ("Read more" after answering).
    String? articleId,
  }) = _QuestionDraft;

  /// Vietnamese options are shown only when every option is translated, so a
  /// reader never sees answers in two languages.
  bool get optionsTranslated => options.every((o) => o.viValue.isNotEmpty);
}
