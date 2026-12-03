import 'package:dartz/dartz.dart';

import '../../../../core/clock/clock.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failure_mapper.dart';
import '../../../../core/typedefs/typedefs.dart';
import '../../../encyclopedia/data/datasources/encyclopedia_remote_datasource.dart';
import '../../../encyclopedia/data/models/article_model.dart';
import '../../../quizzes/data/datasources/quiz_remote_datasource.dart';
import '../../../quizzes/domain/entities/quiz.dart';
import '../../domain/entities/daily_pick.dart';
import '../../domain/repositories/today_repository.dart';
import '../datasources/today_remote_datasource.dart';
import '../models/daily_schedule_model.dart';

/// Editor's schedule first; otherwise a deterministic rotation keyed by the
/// day number, so everyone sees the same pick on the same date.
class TodayRepositoryImpl implements TodayRepository {
  TodayRepositoryImpl(this._today, this._content, this._quizzes);

  final TodayRemoteDataSource _today;
  final EncyclopediaRemoteDataSource _content;
  final QuizRemoteDataSource _quizzes;

  @override
  ResultFuture<DailyPick> getDailyPick(DateTime localNow) async {
    try {
      final key = dateKey(localNow);
      final day = dayNumber(localNow);
      final schedule = await _today.getSchedule(key);

      final scheduled = await _scheduledArticle(schedule);
      final article = scheduled ?? await _rotatedArticle(day);
      final hook = (scheduled != null ? schedule?.hook : null) ?? hookFor(article);

      return Right(DailyPick(
        dateKey: key,
        article: article.toEntity(),
        hook: hook,
        question: await _question(schedule, day),
      ));
    } catch (e, st) {
      return Left(mapToFailure(e, st));
    }
  }

  /// First key fact as "label: value", else the summary.
  static String hookFor(ArticleModel article) {
    final fact = article.keyFacts.firstOrNull;
    return fact == null ? article.summary : '${fact.label}: ${fact.value}';
  }

  Future<ArticleModel?> _scheduledArticle(DailyScheduleModel? schedule) async {
    final id = schedule?.articleId;
    if (id == null || id.isEmpty) return null;
    try {
      return await _content.getArticle(id);
    } on NotFoundException {
      return null; // unpublished or deleted: fall back to the rotation
    }
  }

  Future<ArticleModel> _rotatedArticle(int day) async {
    final all = await _content.getPublishedArticles();
    if (all.isEmpty) throw const NotFoundException('published articles');
    return all[day % all.length];
  }

  /// Never fails the whole pick: a missing quiz just hides the card.
  Future<DailyQuestion?> _question(DailyScheduleModel? schedule, int day) async {
    try {
      if (schedule?.quizId case final quizId? when quizId.isNotEmpty) {
        final quiz = (await _quizzes.getQuiz(quizId)).toEntity();
        final i = schedule?.questionIndex ?? 0;
        if (i >= 0 && i < quiz.questions.length) {
          return DailyQuestion(
            quizId: quiz.id,
            quizTitle: quiz.title,
            question: quiz.questions[i],
          );
        }
      }
    } on NotFoundException {
      // fall through to the rotation
    }
    try {
      final pool = <(Quiz, QuizQuestion)>[
        for (final model in await _quizzes.getQuizzes())
          for (final q in model.toEntity().questions) (model.toEntity(), q),
      ];
      if (pool.isEmpty) return null;
      final (quiz, question) = pool[day % pool.length];
      return DailyQuestion(quizId: quiz.id, quizTitle: quiz.title, question: question);
    } catch (_) {
      return null;
    }
  }
}
