import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/staff.dart';
import '../../../core/firebase/firebase_providers.dart';
import '../../../core/firestore/staff_write.dart';
import '../../../core/model/workflow.dart';
import '../domain/path_draft.dart';
import 'path_codec.dart';

final pathsRepositoryProvider = Provider((ref) => PathsRepository(ref.watch(firestoreProvider)));

final pathsProvider = StreamProvider<List<PathDraft>>(
  (ref) => ref.watch(pathsRepositoryProvider).watchAll(),
);

class PathsRepository {
  PathsRepository(this._db);
  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col => _db.collection('paths');

  Stream<List<PathDraft>> watchAll() => _col.orderBy('order').snapshots().map(
        (s) => [for (final d in s.docs) PathCodec.fromDoc(d.id, d.data())],
      );

  Future<PathDraft?> get(String id) async {
    final d = await _col.doc(id).get();
    final data = d.data();
    return data == null ? null : PathCodec.fromDoc(d.id, data);
  }

  Future<PathDraft> save({
    required PathDraft edited,
    required PathDraft? original,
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
    final draft = edited.copyWith(
      status: plan.status,
      publishedAt: original?.publishedAt,
    );
    final doc = stampedBy(staff, PathCodec.toDoc(draft));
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
