import 'package:flutter_riverpod/legacy.dart';

import '../../../../core/storage/prefs_service.dart';
import '../../domain/entities/daily_pick.dart';
import 'today_layout_state.dart';

/// Which Today cards show. Stored per device; "hide for today" entries for
/// other dates are ignored (and pruned on the next write).
class TodayLayoutNotifier extends StateNotifier<TodayLayoutState> {
  TodayLayoutNotifier(this._prefs, this._todayKey) : super(_load(_prefs, _todayKey));

  final PrefsService _prefs;
  final String _todayKey;

  static TodayLayoutState _load(PrefsService prefs, String todayKey) =>
      TodayLayoutState(
        hiddenToday: {
          for (final e in prefs.todayHidden.entries)
            if (e.value == todayKey) ?TodayCard.fromWire(e.key),
        },
        disabled: {
          for (final w in prefs.todayDisabled) ?TodayCard.fromWire(w),
        },
      );

  Future<void> hideForToday(TodayCard card) async {
    state = state.copyWith(hiddenToday: {...state.hiddenToday, card});
    await _persist();
  }

  Future<void> disable(TodayCard card) async {
    state = state.copyWith(disabled: {...state.disabled, card});
    await _persist();
  }

  Future<void> setEnabled(TodayCard card, bool enabled) async {
    state = state.copyWith(
      disabled: enabled
          ? ({...state.disabled}..remove(card))
          : {...state.disabled, card},
      // Re-enabling also un-hides it for today, so the switch has an effect.
      hiddenToday: enabled
          ? ({...state.hiddenToday}..remove(card))
          : state.hiddenToday,
    );
    await _persist();
  }

  /// Undo for either kind of hide.
  Future<void> restore(TodayCard card) => setEnabled(card, true);

  Future<void> _persist() async {
    await _prefs.setTodayHidden({
      for (final c in state.hiddenToday) c.wire: _todayKey,
    });
    await _prefs.setTodayDisabled({for (final c in state.disabled) c.wire});
  }
}
