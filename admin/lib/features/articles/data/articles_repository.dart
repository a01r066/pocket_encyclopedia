import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/staff.dart';
import '../../../core/firebase/firebase_providers.dart';
import '../../../core/firestore/staff_write.dart';
import '../../../core/model/content_status.dart';
import '../../../core/model/search_terms.dart';
import '../../../core/model/workflow.dart';
import '../domain/article_draft.dart';
import 'article_codec.dart';

final articlesRepositoryProvider = Provider(
  (ref) => ArticlesRepository(ref.watch(firestoreProvider), () => ref.read(storageProvider)),
);

class ArticlesResult {
  const ArticlesResult(this.items, this.cursor, {required this.hasMore});
  final List<ArticleDraft> items;
  final DocumentSnapshot<Map<String, dynamic>>? cursor;
  final bool hasMore;
}

class ArticlesRepository {
  ArticlesRepository(this._db, this._storage);

  final FirebaseFirestore _db;
  /// Created on first upload, so reading articles never needs Storage.
  final FirebaseStorage Function() _storage;

  CollectionReference<Map<String, dynamic>> get _col => _db.collection('articles');

  /// One page of articles by title. A [search] uses the same keywords as the
  /// app's search; status and category then filter the results.
  Future<ArticlesResult> page({
    ContentStatus? status,
    String? categoryId,
    String search = '',
    DocumentSnapshot<Map<String, dynamic>>? after,
    int limit = 50,
  }) async {
    final terms = searchTermsFor([search]);
    Query<Map<String, dynamic>> q = _col;
    if (terms.isNotEmpty) {
      q = q.where('searchTerms', arrayContains: terms.first);
    } else {
      if (status != null) q = q.where('status', isEqualTo: status.name);
      if (categoryId != null) q = q.where('categoryId', isEqualTo: categoryId);
    }
    q = q.orderBy('title').limit(limit);
    if (after != null) q = q.startAfterDocument(after);
    final snap = await q.get();
    var items = [for (final d in snap.docs) ArticleCodec.fromDoc(d.id, d.data())];
    if (terms.isNotEmpty) {
      items = [
        for (final a in items)
          if ((status == null || a.status == status) &&
              (categoryId == null || a.categoryId == categoryId) &&
              terms.every(ArticleCodec.searchTerms(a).contains))
            a,
      ];
    }
    return ArticlesResult(
      items,
      snap.docs.isEmpty ? after : snap.docs.last,
      hasMore: snap.docs.length == limit,
    );
  }

  Future<ArticleDraft?> get(String id) async {
    final d = await _col.doc(id).get();
    final data = d.data();
    return data == null ? null : ArticleCodec.fromDoc(d.id, data);
  }

  /// English titles for [ids] (missing ids are left out).
  Future<Map<String, String>> titles(List<String> ids) async {
    final out = <String, String>{};
    for (final chunk in chunks(ids.toSet().toList())) {
      final snap = await _col.where(FieldPath.documentId, whereIn: chunk).get();
      for (final d in snap.docs) {
        out[d.id] = (d.data()['title'] as String?) ?? d.id;
      }
    }
    return out;
  }

  /// Saves [edited] with [action]. [original] is the stored version (null
  /// when creating). Returns the version as saved, timestamps pending.
  Future<ArticleDraft> save({
    required ArticleDraft edited,
    required ArticleDraft? original,
    required Staff staff,
    required WorkflowAction action,
  }) async {
    final plan = planSave(
      staff: staff,
      action: action,
      current: original?.status,
      publishedAt: original?.publishedAt,
      reviewed: original?.isReviewed ?? false,
      contentChanged: original == null || edited.contentOnly != original.contentOnly,
    );
    final draft = edited.copyWith(
      status: plan.status,
      publishedAt: original?.publishedAt,
      reviewedAt: plan.clearReview ? null : original?.reviewedAt,
      reviewedBy: plan.stampReviewedAt
          ? staff.uid
          : (plan.clearReview ? null : original?.reviewedBy),
      updatedAt: original?.updatedAt,
      updatedBy: original?.updatedBy,
    );
    final doc = stampedBy(staff, ArticleCodec.toDoc(draft));
    if (plan.stampPublishedAt) doc['publishedAt'] = FieldValue.serverTimestamp();
    if (plan.stampReviewedAt) doc['reviewedAt'] = FieldValue.serverTimestamp();
    final ref = _col.doc(draft.id);
    if (original == null) {
      await createOnly(_db, ref, doc);
    } else {
      await ref.set(doc);
    }
    return draft;
  }

  Future<void> delete(String id) => _col.doc(id).delete();

  /// Uploads a picture for [docId] and returns its public download URL.
  Future<String> uploadImage({
    required String docId,
    required Uint8List bytes,
    required String fileName,
    required String contentType,
  }) async {
    final safe = fileName.toLowerCase().replaceAll(RegExp(r'[^a-z0-9._-]+'), '-');
    final ref = _storage().ref('content/uploads/$docId/${DateTime.now().millisecondsSinceEpoch}-$safe');
    await ref.putData(
      bytes,
      SettableMetadata(contentType: contentType, cacheControl: 'public, max-age=31536000'),
    );
    return ref.getDownloadURL();
  }
}
