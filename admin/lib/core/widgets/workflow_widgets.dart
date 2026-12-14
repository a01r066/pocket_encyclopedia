import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../firestore/content_history.dart';
import '../model/workflow.dart';
import 'common.dart';

/// What an action needs beyond the save: a note (request changes, reject)
/// or a time (schedule). Null when the person cancels.
Future<({String? note, DateTime? at})?> askWorkflowExtras(BuildContext context, WorkflowAction action, {required String what}) async {
  if (action.needsNote) {
    final note = await askForNote(
      context,
      title: action == WorkflowAction.reject ? 'Reject this $what?' : 'What should change?',
      hint: action == WorkflowAction.reject ? 'Why it won\'t be published (the author sees this)' : 'Notes for the author',
      action: action.label,
    );
    return note == null ? null : (note: note, at: null);
  }
  if (action == WorkflowAction.schedule) {
    final at = await pickFutureDateTime(context);
    return at == null ? null : (note: null, at: at);
  }
  return (note: null, at: null);
}

/// The note an admin left when sending an item back or rejecting it, and
/// when a scheduled item will publish. Reads them from the stored document
/// (the draft's passthrough).
class WorkflowBanner extends StatelessWidget {
  const WorkflowBanner({super.key, required this.stored});
  final Map<String, dynamic> stored;

  @override
  Widget build(BuildContext context) {
    final note = stored['reviewNote'];
    final at = stored['scheduledAt'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (at is Timestamp)
          Card(
            color: AdminColors.infoSoft,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text('Scheduled to publish ${formatDateTime(at.toDate())}. Unpublish to cancel.'),
            ),
          ),
        if (note is Map && (note['text'] as String? ?? '').isNotEmpty)
          Card(
            color: AdminColors.warningSoft,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text('${note['action'] == 'reject' ? 'Rejected' : 'Changes requested'}: ${note['text']}'),
            ),
          ),
      ],
    );
  }
}

final _storedRevisionsProvider =
    StreamProvider.autoDispose.family<List<StoredRevision>, DocumentReference<Map<String, dynamic>>>(
  (ref, doc) => watchStoredRevisions(doc),
);

const _actionLabels = {
  'save': 'Saved',
  'submitForReview': 'Sent for review',
  'backToDraft': 'Back to draft',
  'publish': 'Published',
  'unpublish': 'Unpublished',
  'archive': 'Archived',
  'markReviewed': 'Marked reviewed',
  'requestChanges': 'Changes requested',
  'reject': 'Rejected',
  'schedule': 'Scheduled',
};

/// The last 20 saves of [doc]; Load puts one back in the editor (nothing is
/// stored until the editor saves).
class HistoryCard extends ConsumerWidget {
  const HistoryCard({super.key, required this.doc, required this.describe, required this.onLoad});

  final DocumentReference<Map<String, dynamic>> doc;

  /// A line for each version (usually its English title).
  final String Function(Map<String, dynamic> snapshot) describe;
  final ValueChanged<Map<String, dynamic>> onLoad;

  @override
  Widget build(BuildContext context, WidgetRef ref) => SectionCard(
    title: 'History',
    subtitle: 'The last 20 saves. Load one to see or restore it; nothing changes until you save.',
    child: switch (ref.watch(_storedRevisionsProvider(doc))) {
      AsyncData(:final value) when value.isEmpty => const Text('No saved versions yet.'),
      AsyncData(:final value) => Column(
        children: [
          for (final r in value)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text('${_actionLabels[r.action] ?? r.action} · ${formatDateTime(r.at)}'),
              subtitle: Text(describe(r.snapshot)),
              trailing: TextButton(onPressed: () => onLoad(r.snapshot), child: const Text('Load')),
            ),
        ],
      ),
      AsyncError(:final error) => Text(errorMessage(error)),
      _ => const LinearProgressIndicator(),
    },
  );
}
