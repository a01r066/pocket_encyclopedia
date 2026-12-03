import '../../../../core/typedefs/typedefs.dart';
import '../entities/daily_pick.dart';

abstract interface class TodayRepository {
  /// Picks for the local calendar date of [localNow].
  ResultFuture<DailyPick> getDailyPick(DateTime localNow);
}
