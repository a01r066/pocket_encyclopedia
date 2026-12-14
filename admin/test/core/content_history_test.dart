import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_admin/core/auth/staff.dart';
import 'package:pocket_admin/core/model/content_status.dart';
import 'package:pocket_admin/core/model/localized_text.dart';
import 'package:pocket_admin/core/model/workflow.dart';
import 'package:pocket_admin/features/collections/data/collections_repository.dart';
import 'package:pocket_admin/features/quizzes/data/quizzes_repository.dart';
import 'package:pocket_admin/features/quizzes/domain/quiz_draft.dart';

const editor = Staff(uid: 'ed', role: StaffRole.editor);
const admin = Staff(uid: 'ada', role: StaffRole.admin);

void main() {
  late FakeFirebaseFirestore db;
  late QuizzesRepository quizzes;
  setUp(() {
    db = FakeFirebaseFirestore();
    quizzes = QuizzesRepository(db);
  });

  const quiz = QuizDraft(
    id: 'rocks',
    title: LocalizedText(en: 'Rocks'),
    questions: [QuestionDraft(prompt: LocalizedText(en: 'Hard?'), options: [LocalizedText(en: 'Yes'), LocalizedText(en: 'No')])],
  );

  Future<Map<String, dynamic>> stored() async => (await db.doc('quizzes/rocks').get()).data()!;

  test('quizzes go through review with notes, scheduling and history', () async {
    await quizzes.save(edited: quiz, original: null, staff: editor, action: WorkflowAction.submitForReview);
    var original = await quizzes.get('rocks');
    expect(original!.status, ContentStatus.review);

    await quizzes.save(
      edited: original, original: original, staff: admin,
      action: WorkflowAction.requestChanges, note: 'Add a third option.',
    );
    expect((await stored())['status'], 'draft');
    expect((await stored())['reviewNote']['text'], 'Add a third option.');

    original = await quizzes.get('rocks');
    await quizzes.save(edited: original!, original: original, staff: editor, action: WorkflowAction.submitForReview);
    expect((await stored()).containsKey('reviewNote'), isFalse, reason: 'cleared once sent back for review');

    original = await quizzes.get('rocks');
    expect(
      () => quizzes.save(edited: original!, original: original, staff: admin, action: WorkflowAction.schedule,
          scheduledAt: DateTime.now().subtract(const Duration(hours: 1))),
      throwsA(isA<WorkflowException>()),
    );
    final at = DateTime.now().add(const Duration(days: 1));
    await quizzes.save(edited: original!, original: original, staff: admin, action: WorkflowAction.schedule, scheduledAt: at);
    expect((await stored())['status'], 'scheduled');
    expect(((await stored())['scheduledAt'] as Timestamp).toDate().difference(at).inSeconds.abs(), lessThan(1));

    original = await quizzes.get('rocks');
    await quizzes.save(edited: original!, original: original, staff: admin, action: WorkflowAction.unpublish);
    expect((await stored())['status'], 'draft');
    expect((await stored()).containsKey('scheduledAt'), isFalse);

    final revisions = await db.collection('quizzes/rocks/revisions').get();
    expect(revisions.docs.map((d) => d.data()['action']).toSet(),
        {'submitForReview', 'requestChanges', 'schedule', 'unpublish'});
    expect(revisions.docs.every((d) => d.data()['snapshot'] is Map && d.data()['by'] is String), isTrue);
  });

  test('editors cannot schedule; collections can be scheduled by admins', () async {
    expect(allowedActions(editor, ContentStatus.draft, reviewable: false, schedulable: true),
        isNot(contains(WorkflowAction.schedule)));
    expect(allowedActions(admin, ContentStatus.draft, reviewable: false, schedulable: true),
        contains(WorkflowAction.schedule));
    expect(CollectionsRepository(db).docRef('x').path, 'collections/x');
  });
}
