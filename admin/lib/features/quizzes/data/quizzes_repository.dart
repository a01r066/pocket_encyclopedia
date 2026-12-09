import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/staff.dart';
import '../../../core/firebase/firebase_providers.dart';
import '../../../core/firestore/staff_write.dart';
import '../../../core/model/workflow.dart';
import '../domain/quiz_draft.dart';
import 'quiz_codec.dart';

final quizzesRepositoryProvider = Provider((ref) => QuizzesRepository(ref.watch(firestoreProvider)));

final quizzesProvider = StreamProvider<List<QuizDraft>>(
  (ref) => ref.watch(quizzesRepositoryProvider).watchAll(),
);

class QuizzesRepository {
  QuizzesRepository(this._db);
  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col => _db.collection('quizzes');

  Stream<List<QuizDraft>> watchAll() => _col.orderBy('order').snapshots().map(
        (s) => [for (final d in s.docs) QuizCodec.fromDoc(d.id, d.data())],
      );

  Future<QuizDraft?> get(String id) async {
    final d = await _col.doc(id).get();
    final data = d.data();
    return data == null ? null : QuizCodec.fromDoc(d.id, data);
  }

  Future<QuizDraft> save({
    required QuizDraft edited,
    required QuizDraft? original,
    required Staff staff,
    required WorkflowAction action,
  }) async {
    final plan = planSave(
      staff: staff,
      action: action,
      current: original?.status,
      publishedAt: original?.publishedAt,
      reviewed: false,
      contentChanged: true,
      reviewable: false,
    );
    final draft = edited.copyWith(status: plan.status, publishedAt: original?.publishedAt);
    final doc = stampedBy(staff, QuizCodec.toDoc(draft));
    if (plan.stampPublishedAt) doc['publishedAt'] = FieldValue.serverTimestamp();
    final ref = _col.doc(draft.id);
    if (original == null) {
      await createOnly(_db, ref, doc);
    } else {
      await ref.set(doc);
    }
    return draft;
  }

  Future<void> delete(String id) => _col.doc(id).delete();
}
