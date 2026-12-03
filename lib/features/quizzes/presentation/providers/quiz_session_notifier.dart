import 'package:flutter_riverpod/legacy.dart';

import '../../domain/entities/quiz.dart';
import 'quiz_session_state.dart';

/// Local quiz progress. v1 keeps scores on-device only; persisting them
/// would go through a callable (scores feed future streaks/badges).
class QuizSessionNotifier extends StateNotifier<QuizSessionState> {
  QuizSessionNotifier(Quiz quiz) : super(QuizSessionState(quiz: quiz));

  void answer(int optionIndex) {
    if (state.finished || state.isAnswered) return;
    if (optionIndex < 0 || optionIndex >= state.current.options.length) return;
    state = state.copyWith(
      selected: optionIndex,
      answers: [...state.answers, optionIndex],
    );
  }

  void next() {
    if (!state.isAnswered) return;
    state = state.isLast
        ? state.copyWith(finished: true)
        : state.copyWith(index: state.index + 1, selected: null);
  }

  void restart() => state = QuizSessionState(quiz: state.quiz);
}
