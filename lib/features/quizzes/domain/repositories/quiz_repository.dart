import '../../../../core/typedefs/typedefs.dart';
import '../entities/quiz.dart';

abstract interface class QuizRepository {
  ResultFuture<List<Quiz>> getQuizzes();

  ResultFuture<Quiz> getQuiz(String id);
}
