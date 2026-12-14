import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../firestore/staff_write.dart';
import '../model/content_status.dart';
import '../model/workflow.dart';
import '../../app/theme.dart';

/// A white rounded card with a title, for a group of related fields.
class SectionCard extends StatelessWidget {
  const SectionCard({super.key, required this.title, required this.child, this.trailing, this.subtitle});

  final String title;
  final String? subtitle;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: theme.textTheme.titleMedium),
                        if (subtitle != null) ...[
                          const SizedBox(height: 4),
                          Text(subtitle!, style: theme.textTheme.bodySmall),
                        ],
                      ],
                    ),
                  ),
                  ?trailing,
                ],
              ),
              const SizedBox(height: 16),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key});
  final ContentStatus status;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (status) {
      ContentStatus.published => (AdminColors.positiveSoft, AdminColors.positive),
      ContentStatus.review => (AdminColors.warningSoft, AdminColors.warning),
      ContentStatus.scheduled => (AdminColors.infoSoft, AdminColors.info),
      ContentStatus.archived => (AdminColors.muted, AdminColors.textFaint),
      ContentStatus.draft => (AdminColors.muted, AdminColors.textMuted),
    };
    return SoftPill(label: status.label, background: bg, foreground: fg);
  }
}

/// A small rounded badge with a dot, e.g. "● Live data".
class SoftPill extends StatelessWidget {
  const SoftPill({
    super.key,
    required this.label,
    this.background = AdminColors.positiveSoft,
    this.foreground = AdminColors.positive,
    this.large = false,
  });

  final String label;
  final Color background;
  final Color foreground;
  final bool large;

  @override
  Widget build(BuildContext context) => Container(
        padding: EdgeInsets.symmetric(horizontal: large ? 16 : 10, vertical: large ? 8 : 4),
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(20)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: large ? 8 : 6,
              height: large ? 8 : 6,
              decoration: BoxDecoration(color: foreground, shape: BoxShape.circle),
            ),
            SizedBox(width: large ? 10 : 6),
            Text(label,
                style: TextStyle(color: foreground, fontSize: large ? 15 : 12, fontWeight: FontWeight.w500)),
          ],
        ),
      );
}

/// A rounded, outlined filter button that opens a menu of choices, e.g.
/// "Status: Published ⌄". Shows a darker border while a value is chosen.
class FilterPill<T> extends StatelessWidget {
  const FilterPill({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.icon,
    this.anyLabel = 'Any',
  });

  final String label;
  final T? value;
  final Map<T, String> options;
  final ValueChanged<T?> onChanged;
  final IconData? icon;
  final String anyLabel;

  @override
  Widget build(BuildContext context) {
    final active = value != null;
    return MenuAnchor(
      menuChildren: [
        MenuItemButton(onPressed: () => onChanged(null), child: Text(anyLabel)),
        for (final MapEntry(:key, :value) in options.entries)
          MenuItemButton(onPressed: () => onChanged(key), child: Text(value)),
      ],
      builder: (context, controller, _) => OutlinedButton(
        onPressed: () => controller.isOpen ? controller.close() : controller.open(),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: const StadiumBorder(),
          side: BorderSide(
            color: active ? AdminColors.borderStrong : AdminColors.border,
            width: active ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 10)],
            Text(label, style: TextStyle(fontWeight: active ? FontWeight.w600 : FontWeight.w400)),
            if (active) ...[
              const SizedBox(width: 8),
              Text(options[value] ?? '', style: const TextStyle(color: AdminColors.textMuted)),
            ],
            const SizedBox(width: 6),
            const Icon(Icons.keyboard_arrow_down, size: 20),
          ],
        ),
      ),
    );
  }
}

/// A white rounded card holding rows separated by thin lines.
class ListCard extends StatelessWidget {
  const ListCard({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            for (final (i, c) in children.indexed) ...[
              if (i > 0) const Divider(height: 1),
              c,
            ],
          ],
        ),
      );
}

/// Shows [value] or a loading spinner / error with retry.
class AsyncBody<T> extends StatelessWidget {
  const AsyncBody({super.key, required this.value, required this.data, this.onRetry});

  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => value.when(
        data: data,
        loading: () => const Center(child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator())),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(errorMessage(e), textAlign: TextAlign.center),
                if (onRetry != null) ...[
                  const SizedBox(height: 12),
                  OutlinedButton(onPressed: onRetry, child: const Text('Try again')),
                ],
              ],
            ),
          ),
        ),
      );
}

/// A short, human message for errors from Firebase and the workflow.
String errorMessage(Object e) {
  if (e is WorkflowException || e is IdTakenException) return e.toString();
  if (e is FirebaseFunctionsException) return e.message ?? e.code;
  if (e is FirebaseException) {
    return switch (e.code) {
      'permission-denied' || 'unauthorized' =>
        'You don\'t have permission to do that. Your role may have changed: sign out and in again.',
      'unavailable' => 'Can\'t reach Firebase. Check your connection.',
      'failed-precondition' => e.message?.contains('index') == true
          ? 'A Firestore index is still building. Try again in a few minutes.'
          : (e.message ?? e.code),
      _ => e.message ?? e.code,
    };
  }
  return '$e';
}

void showError(BuildContext context, Object e) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(errorMessage(e)),
    backgroundColor: Theme.of(context).colorScheme.error,
  ));
}

void showDone(BuildContext context, String message) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

/// Asks before something destructive. With [typeToConfirm], the button only
/// enables once that text is typed.
Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String message,
  String action = 'Delete',
  bool destructive = true,
  String? typeToConfirm,
}) async {
  var typed = '';
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) {
        final enabled = typeToConfirm == null || typed.trim() == typeToConfirm;
        final scheme = Theme.of(context).colorScheme;
        return AlertDialog(
          title: Text(title),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(message),
                if (typeToConfirm != null) ...[
                  const SizedBox(height: 16),
                  TextField(
                    autofocus: true,
                    onChanged: (v) => setState(() => typed = v),
                    decoration: InputDecoration(labelText: 'Type "$typeToConfirm" to confirm'),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
            FilledButton(
              style: destructive ? FilledButton.styleFrom(backgroundColor: scheme.error) : null,
              onPressed: enabled ? () => Navigator.pop(context, true) : null,
              child: Text(action),
            ),
          ],
        );
      },
    ),
  );
  return ok ?? false;
}

final _dateTime = DateFormat('d MMM y, HH:mm');
final _date = DateFormat('d MMM y');

String formatDateTime(DateTime? d) => d == null ? '–' : _dateTime.format(d.toLocal());
String formatDate(DateTime? d) => d == null ? '–' : _date.format(d.toLocal());

/// Page frame: serif title, subtitle and actions, then the content.
class PageFrame extends StatelessWidget {
  const PageFrame({super.key, required this.title, required this.child, this.actions = const [], this.subtitle});

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(40, 36, 40, 20),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: 16,
            runSpacing: 16,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: theme.textTheme.displaySmall),
                  if (subtitle != null) ...[
                    const SizedBox(height: 8),
                    Text(subtitle!, style: theme.textTheme.bodyLarge?.copyWith(color: AdminColors.textMuted)),
                  ],
                ],
              ),
              Wrap(spacing: 12, runSpacing: 12, children: actions),
            ],
          ),
        ),
        Expanded(child: child),
      ],
    );
  }
}

/// A list of editable items with move up/down, remove and add.
class ListEditor<T> extends StatelessWidget {
  const ListEditor({
    super.key,
    required this.items,
    required this.onChanged,
    required this.itemBuilder,
    required this.create,
    required this.addLabel,
    this.itemTitle,
    this.enabled = true,
  });

  final List<T> items;
  final ValueChanged<List<T>> onChanged;
  final Widget Function(BuildContext context, int index, T item, ValueChanged<T> update) itemBuilder;
  final T Function() create;
  final String addLabel;
  final String Function(int index)? itemTitle;
  final bool enabled;

  void _move(int from, int to) {
    final next = [...items];
    final item = next.removeAt(from);
    next.insert(to, item);
    onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, item) in items.indexed)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.fromLTRB(16, 6, 6, 16),
            decoration: BoxDecoration(
              color: AdminColors.muted,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(itemTitle?.call(i) ?? '#${i + 1}',
                          style: theme.textTheme.labelLarge),
                    ),
                    IconButton(
                      tooltip: 'Move up',
                      icon: const Icon(Icons.arrow_upward, size: 18),
                      onPressed: enabled && i > 0 ? () => _move(i, i - 1) : null,
                    ),
                    IconButton(
                      tooltip: 'Move down',
                      icon: const Icon(Icons.arrow_downward, size: 18),
                      onPressed: enabled && i < items.length - 1 ? () => _move(i, i + 1) : null,
                    ),
                    IconButton(
                      tooltip: 'Remove',
                      icon: const Icon(Icons.delete_outline, size: 18),
                      onPressed: enabled ? () => onChanged([...items]..removeAt(i)) : null,
                    ),
                  ],
                ),
                itemBuilder(context, i, item, (v) => onChanged([...items]..[i] = v)),
              ],
            ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: enabled ? () => onChanged([...items, create()]) : null,
            icon: const Icon(Icons.add),
            label: Text(addLabel),
          ),
        ),
      ],
    );
  }
}

/// Asks for a short note (e.g. what to change). Null when cancelled. With
/// [optional] the note may be left empty (returns ''); otherwise the button
/// stays off until something is written.
Future<String?> askForNote(
  BuildContext context, {
  required String title,
  required String hint,
  required String action,
  bool optional = false,
}) =>
    showDialog<String>(
      context: context,
      builder: (_) => _NoteDialog(title: title, hint: hint, action: action, optional: optional),
    );

class _NoteDialog extends StatefulWidget {
  const _NoteDialog({required this.title, required this.hint, required this.action, required this.optional});
  final String title;
  final String hint;
  final String action;
  final bool optional;

  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  // Owned by the dialog so it outlives the closing animation.
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = _controller.text.trim();
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 460,
        child: TextField(
          controller: _controller,
          autofocus: true,
          minLines: 3,
          maxLines: 6,
          maxLength: 1000,
          decoration: InputDecoration(labelText: widget.hint),
          onChanged: (_) => setState(() {}),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: widget.optional || text.isNotEmpty ? () => Navigator.pop(context, _controller.text.trim()) : null,
          child: Text(widget.action),
        ),
      ],
    );
  }
}

/// Picks a date and time in the future. Null when cancelled.
Future<DateTime?> pickFutureDateTime(BuildContext context) async {
  final now = DateTime.now();
  final date = await showDatePicker(
    context: context,
    firstDate: now,
    lastDate: now.add(const Duration(days: 365)),
    initialDate: now.add(const Duration(days: 1)),
  );
  if (date == null || !context.mounted) return null;
  final time = await showTimePicker(context: context, initialTime: const TimeOfDay(hour: 8, minute: 0));
  if (time == null) return null;
  return DateTime(date.year, date.month, date.day, time.hour, time.minute);
}
