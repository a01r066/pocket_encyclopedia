import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/bookmark_model.dart';

/// `users/{uid}/bookmarks/{articleId}` — owner-only per security rules.
class BookmarksRemoteDataSource {
  BookmarksRemoteDataSource(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _col(String uid) =>
      _db.collection('users').doc(uid).collection('bookmarks');

  Stream<List<BookmarkModel>> watchBookmarks(String uid) => _col(uid)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snap) => [
            for (final d in snap.docs)
              BookmarkModel.fromJson({...d.data(), 'articleId': d.id}),
          ]);

  Future<void> add(String uid, BookmarkModel bookmark) =>
      _col(uid).doc(bookmark.articleId).set({
        ...bookmark.toJson()..remove('createdAt'),
        // Rules require createdAt == request.time.
        'createdAt': FieldValue.serverTimestamp(),
      });

  Future<void> remove(String uid, String articleId) =>
      _col(uid).doc(articleId).delete();
}
