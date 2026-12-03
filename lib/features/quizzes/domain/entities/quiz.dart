import 'package:freezed_annotation/freezed_annotation.dart';

part 'quiz.freezed.dart';

@freezed
abstract class Quiz with _$Quiz {
  const factory Quiz({
    required String id,
    required String title,
    @Default('') String description,
    String? categoryId,
    required List<QuizQuestion> questions,
  }) = _Quiz;
}

@freezed
abstract class QuizQuestion with _$QuizQuestion {
  const QuizQuestion._();

  const factory QuizQuestion({
    required String prompt,
    required List<String> options,
    required int correctIndex,
    @Default('') String explanation,
    /// Article to read for more, if any.
    String? articleId,
  }) = _QuizQuestion;

  bool isCorrect(int optionIndex) => optionIndex == correctIndex;
}
