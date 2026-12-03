import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/daily_pick.dart';

part 'today_layout_state.freezed.dart';

@freezed
abstract class TodayLayoutState with _$TodayLayoutState {
  const TodayLayoutState._();

  const factory TodayLayoutState({
    /// Hidden until the date changes.
    @Default({}) Set<TodayCard> hiddenToday,
    /// Turned off until switched back on in Customise.
    @Default({}) Set<TodayCard> disabled,
  }) = _TodayLayoutState;

  bool isVisible(TodayCard card) =>
      !hiddenToday.contains(card) && !disabled.contains(card);

  bool isEnabled(TodayCard card) => !disabled.contains(card);
}
