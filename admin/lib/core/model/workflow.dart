import 'package:cloud_firestore/cloud_firestore.dart';

import '../auth/staff.dart';
import 'content_status.dart';

/// What a save does besides storing the edits.
enum WorkflowAction {
  save('Save'),
  submitForReview('Send for review'),
  backToDraft('Back to draft'),
  publish('Publish'),
  unpublish('Unpublish'),
  archive('Archive'),
  markReviewed('Mark reviewed'),
  /// Admin, on an item in review: back to draft with a note to the author.
  requestChanges('Request changes'),
  /// Admin, on an item in review: archived with a note saying why.
  reject('Reject'),
  /// Admin: publish automatically at a chosen time (articles, quizzes,
  /// paths, collections, answers, field guides).
  schedule('Schedule');

  const WorkflowAction(this.label);
  final String label;

  bool get adminOnly =>
      const {publish, unpublish, archive, markReviewed, requestChanges, reject, schedule}.contains(this);

  /// Actions that ask for a note to the author.
  bool get needsNote => this == requestChanges || this == reject;
}

class WorkflowException implements Exception {
  const WorkflowException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// The result of applying an action: the status to store and which
/// server timestamps to set. Mirrors firebase/firestore.rules, so the
/// portal never attempts a write the rules would reject.
class WorkflowPlan {
  const WorkflowPlan({
    required this.status,
    this.stampPublishedAt = false,
    this.stampReviewedAt = false,
    this.clearReview = false,
  });

  final ContentStatus status;
  final bool stampPublishedAt;
  final bool stampReviewedAt;
  final bool clearReview;
}

/// Which actions [staff] may take on an item whose stored status is
/// [current] (null for a new item).
List<WorkflowAction> allowedActions(
  Staff staff,
  ContentStatus? current, {
  bool reviewable = true,
  bool schedulable = false,
}) {
  if (staff.isAdmin) {
    return [
      WorkflowAction.save,
      if (current == null || current == ContentStatus.draft) WorkflowAction.submitForReview,
      if (current == ContentStatus.review) ...[
        WorkflowAction.requestChanges,
        WorkflowAction.reject,
        WorkflowAction.backToDraft,
      ],
      if (current != ContentStatus.published) WorkflowAction.publish,
      if (schedulable && current != ContentStatus.published) WorkflowAction.schedule,
      if (current == ContentStatus.published || current == ContentStatus.scheduled) WorkflowAction.unpublish,
      if (current != null && current != ContentStatus.archived) WorkflowAction.archive,
      if (reviewable) WorkflowAction.markReviewed,
    ];
  }
  if (current != null && !current.editorCanSet) return const [];
  return [
    WorkflowAction.save,
    if (current != ContentStatus.review) WorkflowAction.submitForReview,
    if (current == ContentStatus.review) WorkflowAction.backToDraft,
  ];
}

/// Decides what saving does.
/// [contentChanged]: readers would see a difference. A review signed off
/// before such a change no longer applies, so it's cleared.
WorkflowPlan planSave({
  required Staff staff,
  required WorkflowAction action,
  required ContentStatus? current,
  required Timestamp? publishedAt,
  required bool reviewed,
  required bool contentChanged,
  bool reviewable = true,
  bool schedulable = false,
}) {
  if (!allowedActions(staff, current, reviewable: reviewable, schedulable: schedulable).contains(action)) {
    throw WorkflowException(staff.isAdmin
        ? '${action.label} is not available here.'
        : 'Only an admin can ${action.label.toLowerCase()} or change published items.');
  }
  final status = switch (action) {
    WorkflowAction.save || WorkflowAction.markReviewed => current ?? ContentStatus.draft,
    WorkflowAction.submitForReview => ContentStatus.review,
    WorkflowAction.backToDraft || WorkflowAction.unpublish || WorkflowAction.requestChanges =>
      ContentStatus.draft,
    WorkflowAction.publish => ContentStatus.published,
    WorkflowAction.archive || WorkflowAction.reject => ContentStatus.archived,
    WorkflowAction.schedule => ContentStatus.scheduled,
  };
  final signOff = action == WorkflowAction.markReviewed;
  return WorkflowPlan(
    status: status,
    stampPublishedAt: action == WorkflowAction.publish && publishedAt == null,
    stampReviewedAt: signOff,
    clearReview: reviewable && reviewed && contentChanged && !signOff,
  );
}
