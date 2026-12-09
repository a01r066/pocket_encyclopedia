import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/clock/clock.dart';
import '../../../../core/storage/prefs_service.dart';
import '../../../../shared/providers/firebase_providers.dart';
import '../../../profiles/presentation/providers/profiles_providers.dart';
import '../../domain/reader_activity.dart';

/// Reading activity for every reader on this device, by reader id. Stays on
/// the device like the readers themselves.
class ActivityNotifier extends Notifier<Map<String, ReaderActivity>> {
  PrefsService get _prefs => ref.read(prefsProvider);

  @override
  Map<String, ReaderActivity> build() {
    final raw = _prefs.activityJson;
    if (raw == null) return const {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return const {};
      return {
        for (final e in decoded.entries)
          if (e.key is String) e.key as String: ReaderActivity.fromJson(e.value),
      };
    } on FormatException {
      return const {};
    }
  }

  /// The active reader read [articleId] to the end today.
  Future<void> finishArticle(String articleId) => _update(
        (a) => a.finishedOn[articleId] == _today
            ? a
            : a.copyWith(
                finished: {...a.finished, articleId},
                days: {...a.days, _today},
                finishedOn: {...a.finishedOn, articleId: _today},
              ),
      );

  /// The active reader finished a quiz today.
  Future<void> recordActivity() => _update(
        (a) => a.copyWith(days: {...a.days, _today}, quizzesOn: [...a.quizzesOn, _today]),
      );

  /// Forgets a removed reader's activity.
  Future<void> forget(String readerId) async {
    if (!state.containsKey(readerId)) return;
    state = {...state}..remove(readerId);
    await _save();
  }

  String get _today => dateKey(ref.read(clockProvider)());

  Future<void> _update(ReaderActivity Function(ReaderActivity) change) async {
    final id = ref.read(profilesProvider).activeId;
    final before = state[id] ?? ReaderActivity.empty;
    final after = _trim(change(before));
    if (after == before) return;
    state = {...state, id: after};
    await _save();
  }

  ReaderActivity _trim(ReaderActivity a) {
    final today = ref.read(clockProvider)();
    final oldest = dateKey(DateTime(today.year, today.month, today.day - ReaderActivity.keepDays));
    bool recent(String d) => d.compareTo(oldest) > 0;
    final days = {for (final d in a.days) if (recent(d)) d};
    var finished = a.finished;
    if (finished.length > ReaderActivity.keepFinished) {
      finished = finished.skip(finished.length - ReaderActivity.keepFinished).toSet();
    }
    return a.copyWith(
      finished: finished,
      days: days,
      finishedOn: {for (final e in a.finishedOn.entries) if (recent(e.value)) e.key: e.value},
      quizzesOn: [for (final q in a.quizzesOn) if (recent(q)) q],
    );
  }

  Future<void> _save() => _prefs.setActivityJson(
        jsonEncode({for (final e in state.entries) e.key: e.value.toJson()}),
      );
}

final activityProvider =
    NotifierProvider<ActivityNotifier, Map<String, ReaderActivity>>(ActivityNotifier.new);

/// The active reader's activity.
final readerActivityProvider = Provider<ReaderActivity>((ref) {
  final id = ref.watch(profilesProvider.select((s) => s.activeId));
  return ref.watch(activityProvider.select((all) => all[id] ?? ReaderActivity.empty));
});

/// The active reader's streak today.
final streakProvider = Provider<Streak>((ref) {
  final days = ref.watch(readerActivityProvider.select((a) => a.days));
  return Streak.from(days, ref.watch(clockProvider)());
});
