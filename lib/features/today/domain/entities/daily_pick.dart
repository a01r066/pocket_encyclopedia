import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../encyclopedia/domain/entities/article.dart';
import '../../../quizzes/domain/entities/quiz.dart';

part 'daily_pick.freezed.dart';

/// The cards that can appear in the Today section.
enum TodayCard {
  curiosity('curiosity'),
  question('question'),
  continueReading('continue_reading');

  const TodayCard(this.wire);
  final String wire;

  static TodayCard? fromWire(String value) {
    for (final c in values) {
      if (c.wire == value) return c;
    }
    return null;
  }
}

/// Everything Today shows for one local calendar date.
@freezed
abstract class DailyPick with _$DailyPick {
  const factory DailyPick({
    /// "yyyy-MM-dd" in the reader's time zone.
    required String dateKey,
    required Article article,
    /// One-line "Did you know?" hook for the curiosity card.
    required String hook,
    DailyQuestion? question,
  }) = _DailyPick;
}

@freezed
abstract class DailyQuestion with _$DailyQuestion {
  const factory DailyQuestion({
    required String quizId,
    required String quizTitle,
    required QuizQuestion question,
  }) = _DailyQuestion;
}
