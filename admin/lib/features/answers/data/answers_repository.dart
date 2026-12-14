import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/staff.dart';
import '../../../core/firebase/firebase_providers.dart';
import '../../../core/firestore/content_history.dart';
import '../../../core/firestore/staff_write.dart';
import '../../../core/model/workflow.dart';
import '../domain/answer_draft.dart';
import 'answer_codec.dart';

final answersRepositoryProvider = Provider((ref) => AnswersRepository(ref.watch(firestoreProvider)));

final answersProvider = StreamProvider<List<AnswerDraft>>(
  (ref) => ref.watch(answersRepositoryProvider).watchAll(),
);

class AnswersRepository {
  AnswersRepository(this._db);
  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col => _db.collection('answers');

  Stream<List<AnswerDraft>> watchAll() => _col.orderBy('order').snapshots().map(
        (s) => [for (final d in s.docs) AnswerCodec.fromDoc(d.id, d.data())],
      );

  Future<AnswerDraft?> get(String id) async {
    final d = await _col.doc(id).get();
    final data = d.data();
    return data == null ? null : AnswerCodec.fromDoc(d.id, data);
  }

  Future<AnswerDraft> save({
    required AnswerDraft edited,
    required AnswerDraft? original,
    required Staff staff,
    required WorkflowAction action,
    /// Note to the author for "Request changes" and "Reject".
    String? note,
    /// When a scheduled item publishes itself.
    DateTime? scheduledAt,
  }) async {
    checkSchedule(action, scheduledAt);
    final plan = planSave(
      staff: staff,
      action: action,
      current: original?.status,
      publishedAt: original?.publishedAt,
      reviewed: false,
      contentChanged: true,
      reviewable: false,
      schedulable: true,
    );
    final draft = edited.copyWith(
      status: plan.status,
      publishedAt: original?.publishedAt,
    );
    final doc = stampedBy(staff, AnswerCodec.toDoc(draft));
    if (plan.stampPublishedAt) doc['publishedAt'] = FieldValue.serverTimestamp();
    applyWorkflowExtras(doc, action: action, status: plan.status, staff: staff, note: note, scheduledAt: scheduledAt);
    final ref = _col.doc(draft.id);
    if (original == null) {
      await createOnly(_db, ref, doc);
    } else {
      await ref.set(doc);
    }
    await recordRevision(ref, doc, staff, action);
    return draft;
  }

  /// The document, for History.
  DocumentReference<Map<String, dynamic>> docRef(String id) => _col.doc(id);

  Future<void> delete(String id) => _col.doc(id).delete();
}
