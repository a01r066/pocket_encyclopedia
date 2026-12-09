import 'package:flutter/foundation.dart';

import '../../../core/clock/clock.dart';

/// What one reader has done on this device.
@immutable
class ReaderActivity {
  const ReaderActivity({
    this.finished = const {},
    this.days = const {},
    this.finishedOn = const {},
    this.quizzesOn = const [],
  });

  static const empty = ReaderActivity();

  /// Articles read to the end.
  final Set<String> finished;

  /// Local dates ("yyyy-MM-dd") with at least one finished article or quiz.
  final Set<String> days;

  /// When each article was last read to the end (for the family report).
  final Map<String, String> finishedOn;

  /// The date of each finished quiz.
  final List<String> quizzesOn;

  /// Articles read to the end on or after [fromDay] ("yyyy-MM-dd"), newest
  /// first.
  List<String> finishedSince(String fromDay) {
    final hits = [for (final e in finishedOn.entries) if (e.value.compareTo(fromDay) >= 0) e];
    hits.sort((a, b) => b.value.compareTo(a.value));
    return [for (final e in hits) e.key];
  }

  int quizzesSince(String fromDay) => quizzesOn.where((d) => d.compareTo(fromDay) >= 0).length;

  /// Keeps this many days of history (enough for any streak shown).
  static const keepDays = 120;
  static const keepFinished = 3000;

  ReaderActivity copyWith({
    Set<String>? finished,
    Set<String>? days,
    Map<String, String>? finishedOn,
    List<String>? quizzesOn,
  }) =>
      ReaderActivity(
        finished: finished ?? this.finished,
        days: days ?? this.days,
        finishedOn: finishedOn ?? this.finishedOn,
        quizzesOn: quizzesOn ?? this.quizzesOn,
      );

  Map<String, Object> toJson() => {
        'finished': finished.toList(),
        'days': (days.toList()..sort()),
        'finishedOn': finishedOn,
        'quizzesOn': quizzesOn,
      };

  static ReaderActivity fromJson(Object? json) {
    if (json is! Map) return empty;
    Set<String> strings(Object? v) => v is List ? {for (final s in v) if (s is String) s} : {};
    final on = json['finishedOn'];
    final quizzes = json['quizzesOn'];
    return ReaderActivity(
      finished: strings(json['finished']),
      days: strings(json['days']),
      finishedOn: on is Map
          ? {for (final e in on.entries) if (e.key is String && e.value is String) e.key as String: e.value as String}
          : const {},
      quizzesOn: quizzes is List ? [for (final q in quizzes) if (q is String) q] : const [],
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ReaderActivity &&
      setEquals(other.finished, finished) &&
      setEquals(other.days, days) &&
      mapEquals(other.finishedOn, finishedOn) &&
      listEquals(other.quizzesOn, quizzesOn);

  @override
  int get hashCode => Object.hash(
        Object.hashAllUnordered(finished),
        Object.hashAllUnordered(days),
        Object.hashAllUnordered(finishedOn.entries.map((e) => '${e.key}=${e.value}')),
        Object.hashAll(quizzesOn),
      );
}

/// A gentle streak: days in a row with some reading. One missed day in any
/// seven is a rest day and doesn't break it.
@immutable
class Streak {
  const Streak({this.days = 0, this.doneToday = false, this.restDays = const []});

  static const none = Streak();

  /// Active days counted (rest days don't add).
  final int days;
  final bool doneToday;

  /// Missed days the streak was carried over, newest first.
  final List<String> restDays;

  /// Streak counted from [activeDays] as of [today] (local). Today not done
  /// yet doesn't break it: the reader still has the rest of the day.
  static Streak from(Set<String> activeDays, DateTime today) {
    if (activeDays.isEmpty) return none;
    DateTime day(int back) => DateTime(today.year, today.month, today.day - back);
    bool active(int back) => activeDays.contains(dateKey(day(back)));

    final doneToday = active(0);
    var count = 0;
    final rest = <int>[];
    var back = doneToday ? 0 : 1;
    while (back < ReaderActivity.keepDays) {
      if (active(back)) {
        count++;
        back++;
        continue;
      }
      // A single missed day, no other rest day within the 6 days after it,
      // and reading the day before: carry the streak over it.
      final recentRest = rest.isNotEmpty && back - rest.last < 7;
      if (count > 0 && !recentRest && active(back + 1)) {
        rest.add(back);
        back++;
        continue;
      }
      break;
    }
    return Streak(
      days: count,
      doneToday: doneToday,
      restDays: [for (final b in rest) dateKey(day(b))],
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Streak &&
      other.days == days &&
      other.doneToday == doneToday &&
      listEquals(other.restDays, restDays);

  @override
  int get hashCode => Object.hash(days, doneToday, Object.hashAll(restDays));
}
