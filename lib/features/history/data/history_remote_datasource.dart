import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/history_entry.dart';

/// `users/{uid}/history/{articleId}`: owner-only. The rules refuse a write
/// whose `readAt` is older than what is stored, so the newest reading wins
/// even when an offline device catches up later.
class HistoryRemoteDataSource {
  HistoryRemoteDataSource(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _col(String uid) =>
      _db.collection('users').doc(uid).collection('history');

  Stream<List<HistoryEntry>> watch(String uid, {int limit = 100}) => _col(uid)
      .orderBy('readAt', descending: true)
      .limit(limit)
      .snapshots()
      .map((s) => [
            for (final d in s.docs)
              ?HistoryEntry.fromJson({
                ...d.data(),
                'articleId': d.id,
                'readAt': (d.data()['readAt'] as Timestamp?)?.toDate(),
              }),
          ]);

  Future<void> put(String uid, HistoryEntry e) => _col(uid).doc(e.articleId).set({
    'articleId': e.articleId,
    'title': e.title,
    'categoryId': e.categoryId,
    'progress': e.progress,
    'language': e.language,
    'readAt': Timestamp.fromDate(e.readAt),
    'syncedAt': FieldValue.serverTimestamp(),
  });

  Future<void> remove(String uid, String articleId) => _col(uid).doc(articleId).delete();

  Future<void> clear(String uid) async {
    final snap = await _col(uid).get();
    for (var i = 0; i < snap.docs.length; i += 400) {
      final batch = _db.batch();
      for (final d in snap.docs.skip(i).take(400)) {
        batch.delete(d.reference);
      }
      await batch.commit();
    }
  }
}
