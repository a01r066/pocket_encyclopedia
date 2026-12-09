import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../../core/locale/content_language.dart';
import '../../../../core/typedefs/typedefs.dart';
import '../../../../shared/providers/firebase_providers.dart';
import '../../data/datasources/quiz_remote_datasource.dart';
import '../../data/repositories/quiz_repository_impl.dart';
import '../../domain/entities/quiz.dart';
import '../../domain/repositories/quiz_repository.dart';
import 'quiz_session_notifier.dart';
import 'quiz_session_state.dart';

final quizDataSourceProvider =
    Provider((ref) => QuizRemoteDataSource(
          ref.watch(firestoreProvider),
          language: ref.watch(contentLanguageProvider),
        ));

final quizRepositoryProvider = Provider<QuizRepository>(
  (ref) => QuizRepositoryImpl(ref.watch(quizDataSourceProvider)),
);

final quizzesProvider = FutureProvider.autoDispose<List<Quiz>>(
  (ref) async =>
      (await ref.watch(quizRepositoryProvider).getQuizzes()).getOrThrow(),
);

final quizProvider = FutureProvider.autoDispose.family<Quiz, String>(
  (ref, id) async =>
      (await ref.watch(quizRepositoryProvider).getQuiz(id)).getOrThrow(),
);

final quizSessionProvider = StateNotifierProvider.autoDispose
    .family<QuizSessionNotifier, QuizSessionState, Quiz>(
  (ref, quiz) => QuizSessionNotifier(quiz),
);
