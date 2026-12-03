import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/quiz.dart';

part 'quiz_session_state.freezed.dart';

@freezed
abstract class QuizSessionState with _$QuizSessionState {
  const QuizSessionState._();

  const factory QuizSessionState({
    required Quiz quiz,
    @Default(0) int index,
    /// Option chosen for the current question; null until answered.
    int? selected,
    /// One chosen option index per answered question.
    @Default([]) List<int> answers,
    @Default(false) bool finished,
  }) = _QuizSessionState;

  QuizQuestion get current => quiz.questions[index];
  bool get isAnswered => selected != null;
  bool get isLast => index == quiz.questions.length - 1;
  int get total => quiz.questions.length;

  int get score {
    var s = 0;
    for (var i = 0; i < answers.length; i++) {
      if (quiz.questions[i].isCorrect(answers[i])) s++;
    }
    return s;
  }
}
