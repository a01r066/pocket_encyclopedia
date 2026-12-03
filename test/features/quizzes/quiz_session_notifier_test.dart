import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_encyclopedia/features/quizzes/data/models/quiz_model.dart';
import 'package:pocket_encyclopedia/features/quizzes/domain/entities/quiz.dart';
import 'package:pocket_encyclopedia/features/quizzes/presentation/providers/quiz_session_notifier.dart';

const _quiz = Quiz(
  id: 'q',
  title: 'Test',
  questions: [
    QuizQuestion(prompt: 'A?', options: ['x', 'y'], correctIndex: 0),
    QuizQuestion(prompt: 'B?', options: ['x', 'y', 'z'], correctIndex: 2),
  ],
);

void main() {
  test('answers lock in, advance, and score', () {
    final n = QuizSessionNotifier(_quiz);
    n.next(); // ignored before answering
    expect(n.state.index, 0);

    n.answer(0);
    n.answer(1); // ignored: already answered
    expect(n.state.selected, 0);
    expect(n.state.answers, [0]);

    n.next();
    expect(n.state.index, 1);
    expect(n.state.selected, isNull);

    n.answer(1); // wrong
    n.next();
    expect(n.state.finished, isTrue);
    expect(n.state.score, 1);
    expect(n.state.total, 2);
  });

  test('restart resets progress', () {
    final n = QuizSessionNotifier(_quiz)
      ..answer(0)
      ..next();
    n.restart();
    expect(n.state.index, 0);
    expect(n.state.answers, isEmpty);
  });

  test('out-of-range options are ignored', () {
    final n = QuizSessionNotifier(_quiz)..answer(5);
    expect(n.state.isAnswered, isFalse);
  });

  test('model drops questions with an invalid answer index', () {
    final quiz = QuizModel.fromJson({
      'id': 'm',
      'title': 'M',
      'questions': [
        {'prompt': 'ok', 'options': ['a', 'b'], 'correctIndex': 1},
        {'prompt': 'bad', 'options': ['a'], 'correctIndex': 3},
      ],
    }).toEntity();
    expect(quiz.questions.map((q) => q.prompt), ['ok']);
  });
}
