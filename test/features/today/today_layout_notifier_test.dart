import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_encyclopedia/core/storage/prefs_service.dart';
import 'package:pocket_encyclopedia/features/today/domain/entities/daily_pick.dart';
import 'package:pocket_encyclopedia/features/today/presentation/providers/today_layout_notifier.dart';

import '../../helpers/fixtures.dart';

void main() {
  late PrefsService prefs;

  setUp(() async => prefs = await testPrefs());

  test('hide for today lasts only until the date changes', () async {
    final today = TodayLayoutNotifier(prefs, '2026-12-03');
    await today.hideForToday(TodayCard.curiosity);
    expect(today.state.isVisible(TodayCard.curiosity), isFalse);

    // Same day, new launch.
    expect(TodayLayoutNotifier(prefs, '2026-12-03').state.isVisible(TodayCard.curiosity), isFalse);
    // Next day.
    expect(TodayLayoutNotifier(prefs, '2026-12-04').state.isVisible(TodayCard.curiosity), isTrue);
  });

  test("don't show persists across days until re-enabled", () async {
    final n = TodayLayoutNotifier(prefs, '2026-12-03');
    await n.disable(TodayCard.question);
    final later = TodayLayoutNotifier(prefs, '2027-01-01');
    expect(later.state.isEnabled(TodayCard.question), isFalse);

    await later.setEnabled(TodayCard.question, true);
    expect(TodayLayoutNotifier(prefs, '2027-01-02').state.isVisible(TodayCard.question), isTrue);
  });

  test('restore undoes either kind of hide', () async {
    final n = TodayLayoutNotifier(prefs, '2026-12-03');
    await n.hideForToday(TodayCard.continueReading);
    await n.restore(TodayCard.continueReading);
    expect(n.state.isVisible(TodayCard.continueReading), isTrue);
  });
}
