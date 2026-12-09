import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_admin/core/auth/staff.dart';
import 'package:pocket_admin/core/model/content_status.dart';
import 'package:pocket_admin/core/model/slug.dart';
import 'package:pocket_admin/core/model/workflow.dart';

const editor = Staff(uid: 'ed', role: StaffRole.editor);
const admin = Staff(uid: 'ada', role: StaffRole.admin);

WorkflowPlan plan(Staff s, WorkflowAction a, ContentStatus? current,
        {bool reviewed = false, bool changed = true, Timestamp? publishedAt}) =>
    planSave(
      staff: s,
      action: a,
      current: current,
      publishedAt: publishedAt,
      reviewed: reviewed,
      contentChanged: changed,
    );

void main() {
  group('editors', () {
    test('create drafts and send them for review', () {
      expect(plan(editor, WorkflowAction.save, null).status, ContentStatus.draft);
      expect(plan(editor, WorkflowAction.submitForReview, ContentStatus.draft).status, ContentStatus.review);
      expect(plan(editor, WorkflowAction.backToDraft, ContentStatus.review).status, ContentStatus.draft);
    });

    test('cannot publish or touch published and archived items', () {
      expect(() => plan(editor, WorkflowAction.publish, ContentStatus.review), throwsA(isA<WorkflowException>()));
      expect(() => plan(editor, WorkflowAction.save, ContentStatus.published), throwsA(isA<WorkflowException>()));
      expect(allowedActions(editor, ContentStatus.archived), isEmpty);
      expect(allowedActions(editor, ContentStatus.draft).any((a) => a.adminOnly), isFalse);
    });

    test('changing reviewed content clears the review', () {
      expect(plan(editor, WorkflowAction.save, ContentStatus.review, reviewed: true).clearReview, isTrue);
      expect(plan(editor, WorkflowAction.submitForReview, ContentStatus.draft, reviewed: true, changed: false).clearReview,
          isFalse);
    });
  });

  group('admins', () {
    test('publish once and keep the first publish date', () {
      final first = plan(admin, WorkflowAction.publish, ContentStatus.review);
      expect(first.status, ContentStatus.published);
      expect(first.stampPublishedAt, isTrue);
      final again = plan(admin, WorkflowAction.publish, ContentStatus.draft, publishedAt: Timestamp.now());
      expect(again.stampPublishedAt, isFalse);
    });

    test('sign off reviews without clearing them', () {
      final p = plan(admin, WorkflowAction.markReviewed, ContentStatus.published, reviewed: true);
      expect(p.stampReviewedAt, isTrue);
      expect(p.clearReview, isFalse);
      expect(p.status, ContentStatus.published);
    });

    test('unpublish and archive', () {
      expect(plan(admin, WorkflowAction.unpublish, ContentStatus.published).status, ContentStatus.draft);
      expect(plan(admin, WorkflowAction.archive, ContentStatus.published).status, ContentStatus.archived);
      expect(allowedActions(admin, ContentStatus.published), isNot(contains(WorkflowAction.publish)));
    });

    test('quizzes have no review sign-off', () {
      expect(allowedActions(admin, ContentStatus.draft, reviewable: false), isNot(contains(WorkflowAction.markReviewed)));
    });
  });

  test('slugs make valid document ids, including from Vietnamese', () {
    expect(slugify('Why do volcanoes erupt?'), 'why-do-volcanoes-erupt');
    expect(slugify('Cầu vồng & Mây'), 'cau-vong-may');
    expect(docIdPattern.hasMatch(slugify('Đường Hồ Chí Minh')), isTrue);
    expect(slugify('x' * 100).length, 80);
  });
}
