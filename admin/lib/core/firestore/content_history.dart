import 'package:cloud_firestore/cloud_firestore.dart';

import '../auth/staff.dart';
import '../model/content_status.dart';
import '../model/workflow.dart';
import 'staff_write.dart';

/// Review notes, scheduling and revisions for quizzes, paths, collections,
/// answers and field guides: the same behaviour articles have (v2.0), in
/// one place. Articles keep their own copy in articles_repository.dart.

/// Checks a schedule time before anything is written.
void checkSchedule(WorkflowAction action, DateTime? scheduledAt) {
  if (action == WorkflowAction.schedule && (scheduledAt == null || !scheduledAt.isAfter(DateTime.now()))) {
    throw const WorkflowException('Choose a time in the future.');
  }
}

/// Sets or clears `reviewNote` and `scheduledAt` on [doc] (the document
/// about to be written, whose passthrough still holds the old values).
void applyWorkflowExtras(
  Map<String, dynamic> doc, {
  required WorkflowAction action,
  required ContentStatus status,
  required Staff staff,
  String? note,
  DateTime? scheduledAt,
}) {
  if (action.needsNote) {
    doc['reviewNote'] = {
      'text': (note ?? '').trim(),
      'action': action.name,
      'by': staff.uid,
      'at': FieldValue.serverTimestamp(),
    };
  } else if (const {WorkflowAction.submitForReview, WorkflowAction.publish, WorkflowAction.schedule}.contains(action)) {
    doc.remove('reviewNote');
  }
  if (status == ContentStatus.scheduled) {
    final keep = doc['scheduledAt'];
    doc['scheduledAt'] = scheduledAt != null ? Timestamp.fromDate(scheduledAt) : keep;
  } else {
    doc.remove('scheduledAt');
  }
}

/// Keeps a copy of a save under `<doc>/revisions` (History). Never fails
/// the save: history is a safety net.
Future<void> recordRevision(
  DocumentReference<Map<String, dynamic>> ref,
  Map<String, dynamic> doc,
  Staff staff,
  WorkflowAction action,
) async {
  final snapshot = Map<String, dynamic>.of(doc)..removeWhere((_, v) => v is FieldValue);
  try {
    await ref.collection('revisions').add({
      'snapshot': snapshot,
      'action': action.name,
      'by': staff.uid,
      'at': FieldValue.serverTimestamp(),
    });
  } catch (_) {}
}

/// One saved version, as stored.
class StoredRevision {
  const StoredRevision({required this.id, required this.action, required this.by, required this.at, required this.snapshot});
  final String id;
  final String action;
  final String by;
  final DateTime? at;
  final Map<String, dynamic> snapshot;
}

/// The latest saves of [ref], newest first.
Stream<List<StoredRevision>> watchStoredRevisions(DocumentReference<Map<String, dynamic>> ref, {int limit = 20}) =>
    ref.collection('revisions').orderBy('at', descending: true).limit(limit).snapshots().map((s) => [
          for (final d in s.docs)
            StoredRevision(
              id: d.id,
              action: d.data()['action'] as String? ?? 'save',
              by: d.data()['by'] as String? ?? '',
              at: (d.data()['at'] as Timestamp?)?.toDate(),
              snapshot: Map<String, dynamic>.from(d.data()['snapshot'] as Map? ?? const {}),
            ),
        ]);

/// The whole save for one of those five kinds of item: plan the status,
/// stamp the editor, apply the note and schedule, create or overwrite the
/// document and record a revision.
///
/// [encode] gets the status the plan settled on and returns the document to
/// write; it is called exactly once. Returns that status.
Future<ContentStatus> writeWithWorkflow({
  required FirebaseFirestore db,
  required DocumentReference<Map<String, dynamic>> ref,
  required Staff staff,
  required WorkflowAction action,
  required ContentStatus? current,
  required Timestamp? publishedAt,
  required bool isNew,
  required Map<String, dynamic> Function(ContentStatus status) encode,
  String? note,
  DateTime? scheduledAt,
}) async {
  checkSchedule(action, scheduledAt);
  final plan = planSave(
    staff: staff,
    action: action,
    current: current,
    publishedAt: publishedAt,
    reviewed: false,
    contentChanged: true,
    reviewable: false,
    schedulable: true,
  );
  final doc = stampedBy(staff, encode(plan.status));
  if (plan.stampPublishedAt) doc['publishedAt'] = FieldValue.serverTimestamp();
  applyWorkflowExtras(doc, action: action, status: plan.status, staff: staff, note: note, scheduledAt: scheduledAt);
  if (isNew) {
    await createOnly(db, ref, doc);
  } else {
    await ref.set(doc);
  }
  await recordRevision(ref, doc, staff, action);
  return plan.status;
}
