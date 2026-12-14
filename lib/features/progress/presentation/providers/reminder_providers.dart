import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/providers/firebase_providers.dart';
import '../../data/reminder_service.dart';

/// Local notifications exist on phones and tablets, not in the web reader.
const remindersSupported = !kIsWeb;

final reminderServiceProvider = Provider<ReminderService>((ref) => LocalReminderService());

/// The daily reminder time (minutes after midnight), or null when off. A
/// device setting changed only behind the parental gate.
class ReminderNotifier extends Notifier<int?> {
  static const defaultMinutes = 17 * 60; // 5 pm, after school

  @override
  int? build() => ref.read(prefsProvider).reminderMinutes;

  /// Turns the reminder on at [minutes]. Returns false when notifications
  /// aren't allowed.
  Future<bool> enable(int minutes, {required String title, required String body}) async {
    final service = ref.read(reminderServiceProvider);
    if (!await service.requestPermission()) return false;
    await service.scheduleDaily(minutes, title: title, body: body);
    await ref.read(prefsProvider).setReminderMinutes(minutes);
    if (ref.mounted) state = minutes;
    return true;
  }

  Future<void> disable() async {
    await ref.read(reminderServiceProvider).cancel();
    await ref.read(prefsProvider).setReminderMinutes(null);
    if (ref.mounted) state = null;
  }
}

final reminderProvider = NotifierProvider<ReminderNotifier, int?>(ReminderNotifier.new);
