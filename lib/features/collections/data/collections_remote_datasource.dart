import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firestore/converters.dart';
import '../../../core/firestore/localized_json.dart';
import '../domain/article_collection.dart';

/// Published collections, filtered on status so the rules allow the query
/// (index `collections (status, order)`), and the reader's saved ones
/// (`users/{uid}/savedCollections`, owner-only, immutable).
class CollectionsRemoteDataSource {
  CollectionsRemoteDataSource(this._db, {this.language = 'en'});

  final FirebaseFirestore _db;
  final String language;

  static const path = 'collections';

  Future<List<ArticleCollection>> getCollections() async {
    final snap = await _db
        .collection(path)
        .where('status', isEqualTo: 'published')
        .orderBy('order')
        .get();
    return [
      for (final d in snap.docs) ?ArticleCollection.fromJson(localizedJson(withId(d), language)),
    ];
  }

  CollectionReference<Map<String, dynamic>> _saved(String uid) =>
      _db.collection('users').doc(uid).collection('savedCollections');

  Stream<List<SavedCollection>> watchSaved(String uid) => _saved(uid)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) => [
            for (final d in s.docs)
              SavedCollection(collectionId: d.id, title: (d.data()['title'] as String?) ?? ''),
          ]);

  Future<void> save(String uid, ArticleCollection c) => _saved(uid).doc(c.id).set({
    'collectionId': c.id,
    'title': c.title,
    'createdAt': FieldValue.serverTimestamp(),
  });

  Future<void> unsave(String uid, String collectionId) => _saved(uid).doc(collectionId).delete();
}
