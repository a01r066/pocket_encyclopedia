import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/staff.dart';
import '../../../core/firebase/firebase_providers.dart';
import '../../../core/firestore/content_history.dart';
import '../../../core/model/workflow.dart';
import '../domain/collection_draft.dart';
import 'collection_codec.dart';

final collectionsRepositoryProvider = Provider((ref) => CollectionsRepository(ref.watch(firestoreProvider)));

final collectionsProvider = StreamProvider<List<CollectionDraft>>(
  (ref) => ref.watch(collectionsRepositoryProvider).watchAll(),
);

class CollectionsRepository {
  CollectionsRepository(this._db);
  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col => _db.collection('collections');

  Stream<List<CollectionDraft>> watchAll() => _col.orderBy('order').snapshots().map(
        (s) => [for (final d in s.docs) CollectionCodec.fromDoc(d.id, d.data())],
      );

  Future<CollectionDraft?> get(String id) async {
    final d = await _col.doc(id).get();
    final data = d.data();
    return data == null ? null : CollectionCodec.fromDoc(d.id, data);
  }

  Future<CollectionDraft> save({
    required CollectionDraft edited,
    required CollectionDraft? original,
    required Staff staff,
    required WorkflowAction action,
    /// Note to the author for "Request changes" and "Reject".
    String? note,
    /// When a scheduled item publishes itself.
    DateTime? scheduledAt,
  }) async {
    late CollectionDraft draft;
    await writeWithWorkflow(
      db: _db,
      ref: _col.doc(edited.id),
      staff: staff,
      action: action,
      current: original?.status,
      publishedAt: original?.publishedAt,
      isNew: original == null,
      note: note,
      scheduledAt: scheduledAt,
      encode: (status) => CollectionCodec.toDoc(draft = edited.copyWith(status: status, publishedAt: original?.publishedAt)),
    );
    return draft;
  }

  /// The document, for History.
  DocumentReference<Map<String, dynamic>> docRef(String id) => _col.doc(id);

  Future<void> delete(String id) => _col.doc(id).delete();
}
