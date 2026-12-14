import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/parental_gate.dart';
import '../../../../l10n/l10n.dart';
import '../providers/activity_providers.dart';
import '../providers/reminder_providers.dart';

/// "3-day streak" on Explore, once there is one. Never shows a loss: a
/// broken streak simply isn't shown.
class StreakChip extends ConsumerWidget {
  const StreakChip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streak = ref.watch(streakProvider);
    if (streak.days == 0) return const SizedBox.shrink();
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: ActionChip(
      avatar: Icon(
        Icons.local_fire_department,
        color: streak.doneToday ? const Color(0xFFE8590C) : scheme.outline,
      ),
      label: Text(l10n.streakDays(streak.days)),
      tooltip: streak.doneToday ? l10n.streakDoneToday : l10n.streakReadToday,
      onPressed: () => showStreakSheet(context),
      ),
    );
  }
}

Future<void> showStreakSheet(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => const StreakSheet(),
    );

class StreakSheet extends ConsumerWidget {
  const StreakSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final streak = ref.watch(streakProvider);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.local_fire_department, color: Color(0xFFE8590C), size: 32),
                const SizedBox(width: 8),
                Text(l10n.streakDays(streak.days), style: theme.textTheme.headlineSmall),
              ],
            ),
            const SizedBox(height: 8),
            Text(streak.doneToday ? l10n.streakDoneToday : l10n.streakReadToday,
                style: theme.textTheme.bodyLarge),
            const SizedBox(height: 8),
            Text(
              l10n.streakHowItWorks,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            if (remindersSupported) ...[
              const Divider(height: 32),
              const ReminderControls(),
            ],
          ],
        ),
      ),
    );
  }
}

/// Daily reminder switch and time, behind the parental gate. Used in the
/// streak sheet and Settings → Notifications.
class ReminderControls extends ConsumerWidget {
  const ReminderControls({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final reminder = ref.watch(reminderProvider);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          secondary: const Icon(Icons.notifications_outlined),
          title: Text(l10n.reminderTitle),
          subtitle: Text(reminder == null
              ? l10n.reminderOff
              : l10n.reminderAt(_format(context, reminder))),
          value: reminder != null,
          onChanged: (on) => _change(context, ref, on: on, current: reminder),
        ),
        if (reminder != null)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              icon: const Icon(Icons.schedule),
              label: Text(l10n.reminderChangeTime),
              onPressed: () => _change(context, ref, on: true, current: reminder, pickTime: true),
            ),
          ),
      ],
    );
  }

  static String _format(BuildContext context, int minutes) =>
      MaterialLocalizations.of(context).formatTimeOfDay(
        TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
        alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
      );

  /// Reminders are a parent setting: the gate first, then the time, then the
  /// system permission prompt.
  static Future<void> _change(
    BuildContext context,
    WidgetRef ref, {
    required bool on,
    required int? current,
    bool pickTime = false,
  }) async {
    final l10n = context.l10n;
    if (!await showParentalGate(context) || !context.mounted) return;
    final notifier = ref.read(reminderProvider.notifier);
    if (!on) {
      await notifier.disable();
      return;
    }
    var minutes = current ?? ReminderNotifier.defaultMinutes;
    if (pickTime || current == null) {
      final picked = await showTimePicker(
        context: context,
        initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
        helpText: l10n.reminderPickTime,
      );
      if (picked == null || !context.mounted) return;
      minutes = picked.hour * 60 + picked.minute;
    }
    final ok = await notifier.enable(minutes, title: l10n.reminderNotificationTitle, body: l10n.reminderNotificationBody);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.reminderNotAllowed)));
    }
  }
}
