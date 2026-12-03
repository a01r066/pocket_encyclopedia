import 'package:dartz/dartz.dart';

import '../../../../core/error/failure_mapper.dart';
import '../../../../core/typedefs/typedefs.dart';
import '../../domain/entities/quiz.dart';
import '../../domain/repositories/quiz_repository.dart';
import '../datasources/quiz_remote_datasource.dart';

class QuizRepositoryImpl implements QuizRepository {
  QuizRepositoryImpl(this._remote);

  final QuizRemoteDataSource _remote;

  @override
  ResultFuture<List<Quiz>> getQuizzes() async {
    try {
      final models = await _remote.getQuizzes();
      return Right([
        for (final m in models)
          if (m.toEntity() case final quiz when quiz.questions.isNotEmpty) quiz,
      ]);
    } catch (e, st) {
      return Left(mapToFailure(e, st));
    }
  }

  @override
  ResultFuture<Quiz> getQuiz(String id) async {
    try {
      return Right((await _remote.getQuiz(id)).toEntity());
    } catch (e, st) {
      return Left(mapToFailure(e, st));
    }
  }
}
