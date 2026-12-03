import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/quiz.dart';

part 'quiz_model.freezed.dart';
part 'quiz_model.g.dart';

@freezed
abstract class QuizModel with _$QuizModel {
  const QuizModel._();

  const factory QuizModel({
    required String id,
    required String title,
    @Default('') String description,
    String? categoryId,
    @Default('draft') String status,
    @Default(0) int order,
    @Default([]) List<QuizQuestionModel> questions,
  }) = _QuizModel;

  factory QuizModel.fromJson(Map<String, dynamic> json) =>
      _$QuizModelFromJson(json);

  /// Questions whose answer index is out of range are dropped rather than
  /// shown broken.
  Quiz toEntity() => Quiz(
        id: id,
        title: title,
        description: description,
        categoryId: categoryId,
        questions: [
          for (final q in questions)
            if (q.correctIndex >= 0 && q.correctIndex < q.options.length)
              q.toEntity(),
        ],
      );
}

@freezed
abstract class QuizQuestionModel with _$QuizQuestionModel {
  const QuizQuestionModel._();

  const factory QuizQuestionModel({
    required String prompt,
    required List<String> options,
    required int correctIndex,
    @Default('') String explanation,
    String? articleId,
  }) = _QuizQuestionModel;

  factory QuizQuestionModel.fromJson(Map<String, dynamic> json) =>
      _$QuizQuestionModelFromJson(json);

  QuizQuestion toEntity() => QuizQuestion(
        prompt: prompt,
        options: options,
        correctIndex: correctIndex,
        explanation: explanation,
        articleId: articleId,
      );
}
