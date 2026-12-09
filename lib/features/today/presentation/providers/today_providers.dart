import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../../core/clock/clock.dart';
import '../../../../core/locale/content_language.dart';
import '../../../../core/typedefs/typedefs.dart';
import '../../../../shared/providers/firebase_providers.dart';
import '../../../encyclopedia/presentation/providers/encyclopedia_providers.dart';
import '../../../quizzes/presentation/providers/quiz_providers.dart';
import '../../data/datasources/today_remote_datasource.dart';
import '../../data/repositories/today_repository_impl.dart';
import '../../domain/entities/daily_pick.dart';
import '../../domain/repositories/today_repository.dart';
import 'today_layout_notifier.dart';
import 'today_layout_state.dart';

final todayDataSourceProvider =
    Provider((ref) => TodayRemoteDataSource(
          ref.watch(firestoreProvider),
          language: ref.watch(contentLanguageProvider),
        ));

final todayRepositoryProvider = Provider<TodayRepository>(
  (ref) => TodayRepositoryImpl(
    ref.watch(todayDataSourceProvider),
    ref.watch(encyclopediaDataSourceProvider),
    ref.watch(quizDataSourceProvider),
  ),
);

/// Local date key. Re-evaluated when Explore is refreshed (pull to refresh),
/// so an app left open overnight picks up the new day.
final todayKeyProvider =
    Provider<String>((ref) => dateKey(ref.watch(clockProvider)()));

/// One-shot read per day; no live listener.
final dailyPickProvider = FutureProvider<DailyPick>((ref) async {
  ref.watch(todayKeyProvider);
  final now = ref.read(clockProvider)();
  return (await ref.watch(todayRepositoryProvider).getDailyPick(now))
      .getOrThrow();
});

final todayLayoutProvider =
    StateNotifierProvider<TodayLayoutNotifier, TodayLayoutState>(
  (ref) => TodayLayoutNotifier(
    ref.watch(prefsProvider),
    ref.watch(todayKeyProvider),
  ),
);
