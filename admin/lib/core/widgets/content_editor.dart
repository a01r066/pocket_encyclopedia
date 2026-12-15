import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../auth/staff.dart';
import '../model/content_status.dart';
import '../model/workflow.dart';
import 'common.dart';
import 'unsaved_changes.dart';
import 'workflow_widgets.dart';

/// Shared pieces of the content editors (collections, field guides, paths,
/// quizzes and answers): the header, the read-only notice, the Save card and
/// the save / delete flows. Each editor keeps its own fields and checks.

/// What a workflow save hands back: the stored item as it now reads, which
/// can be null if it vanished between the write and the read.
typedef Saved<D> = ({D? item});

/// Validates, asks for the note or publish time the action needs, runs
/// [save] (which writes, then reads the item back) and reports the result.
///
/// Returns null when the save did not happen: a check failed, the person
/// cancelled, or the write threw (the error has been shown).
Future<Saved<D>?> runWorkflowSave<D>(
  BuildContext context,
  WidgetRef ref, {
  required WorkflowAction action,
  required List<String> problems,
  required String what,
  required String label,
  required ValueChanged<bool> setSaving,
  required Future<D?> Function(({String? note, DateTime? at}) extras) save,
}) async {
  if (problems.isNotEmpty) {
    showError(context, problems.first);
    return null;
  }
  final extras = await askWorkflowExtras(context, action, what: what);
  if (extras == null || !context.mounted) return null;
  setSaving(true);
  try {
    final item = await save(extras);
    ref.read(unsavedChangesProvider.notifier).set(false);
    if (!context.mounted) return null;
    showDone(context, '${action == WorkflowAction.save ? 'Saved' : action.label} · $label');
    return (item: item);
  } catch (e) {
    if (context.mounted) showError(context, e);
    return null;
  } finally {
    if (context.mounted) setSaving(false);
  }
}

/// Asks the person to type the [id] to confirm, then deletes the item.
/// Returns true once it is gone.
Future<bool> confirmAndDelete(
  BuildContext context,
  WidgetRef ref, {
  required String title,
  required String message,
  required String id,
  required Future<void> Function() delete,
}) async {
  if (!await confirm(context, title: title, message: message, typeToConfirm: id)) return false;
  try {
    await delete();
    ref.read(unsavedChangesProvider.notifier).set(false);
    return true;
  } catch (e) {
    if (context.mounted) showError(context, e);
    return false;
  }
}

/// Tells the unsaved-changes guard whether the form differs from what is
/// stored. Deferred to after the frame because editors call it from build
/// callbacks.
void reportUnsaved(State state, WidgetRef ref, bool dirty) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (state.mounted) ref.read(unsavedChangesProvider.notifier).set(dirty);
  });
}

/// Back arrow, title and the stored status.
class EditorHeader extends StatelessWidget {
  const EditorHeader({super.key, required this.title, required this.onBack, this.status});

  final String title;
  final VoidCallback onBack;
  final ContentStatus? status;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(onPressed: onBack, icon: const Icon(Icons.arrow_back)),
        const SizedBox(width: 8),
        Expanded(child: Text(title, style: Theme.of(context).textTheme.headlineMedium)),
        if (status case final s?) StatusChip(s),
      ],
    );
  }
}

/// Shown instead of editable fields when the person may not change the item.
class ReadOnlyNotice extends StatelessWidget {
  const ReadOnlyNotice(this.message, {super.key});
  final String message;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(padding: const EdgeInsets.all(12), child: Text(message)),
  );
}

/// The Save card: open problems, progress, one button per allowed action and
/// (for admins, on stored items) Delete.
class WorkflowActionsCard extends StatelessWidget {
  const WorkflowActionsCard({
    super.key,
    required this.problems,
    required this.saving,
    required this.actions,
    required this.onRun,
    this.onDelete,
    required this.deleteLabel,
  });

  final List<String> problems;
  final bool saving;
  final List<WorkflowAction> actions;
  final ValueChanged<WorkflowAction> onRun;

  /// Null hides the Delete button.
  final VoidCallback? onDelete;
  final String deleteLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SectionCard(
      title: 'Save',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final p in problems) Text('• $p', style: TextStyle(color: theme.colorScheme.error)),
          if (problems.isNotEmpty) const SizedBox(height: 8),
          if (saving) const LinearProgressIndicator(),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final a in actions)
                a == WorkflowAction.save || a == WorkflowAction.publish
                    ? FilledButton(onPressed: saving ? null : () => onRun(a), child: Text(a.label))
                    : OutlinedButton(onPressed: saving ? null : () => onRun(a), child: Text(a.label)),
              if (onDelete != null)
                TextButton(
                  style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error),
                  onPressed: saving ? null : onDelete,
                  child: Text(deleteLabel),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Whether [staff] may delete a stored item from an editor.
bool canDelete(Staff staff, Object? stored) => staff.isAdmin && stored != null;

/// An ordered list of article ids with move up, move down and remove, and an
/// Add button. Used by collections and field guides.
class OrderedArticleList extends StatelessWidget {
  const OrderedArticleList({
    super.key,
    required this.ids,
    required this.titles,
    required this.editable,
    required this.max,
    required this.removeTooltip,
    required this.onChanged,
    required this.onAdd,
  });

  final List<String> ids;

  /// English titles by id; a missing entry shows "Not found".
  final Map<String, String> titles;
  final bool editable;
  final int max;
  final String removeTooltip;
  final ValueChanged<List<String>> onChanged;
  final VoidCallback onAdd;

  void _move(int from, int to) {
    final next = [...ids];
    next.insert(to, next.removeAt(from));
    onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, id) in ids.indexed)
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: Text('${i + 1}.'),
            title: Text(titles[id] ?? id),
            subtitle: titles.containsKey(id) ? Text(id) : const Text('Not found'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Move up',
                  onPressed: editable && i > 0 ? () => _move(i, i - 1) : null,
                  icon: const Icon(Icons.arrow_upward, size: 18),
                ),
                IconButton(
                  tooltip: 'Move down',
                  onPressed: editable && i < ids.length - 1 ? () => _move(i, i + 1) : null,
                  icon: const Icon(Icons.arrow_downward, size: 18),
                ),
                IconButton(
                  tooltip: removeTooltip,
                  onPressed: editable ? () => onChanged([...ids]..removeAt(i)) : null,
                  icon: const Icon(Icons.close, size: 18),
                ),
              ],
            ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: editable && ids.length < max ? onAdd : null,
            icon: const Icon(Icons.add),
            label: const Text('Add article'),
          ),
        ),
      ],
    );
  }
}
