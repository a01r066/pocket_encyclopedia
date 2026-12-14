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
import '../domain/article_checks.dart';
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

/// One saved version of an article.
class Revision {
  const Revision({required this.id, required this.action, required this.by, required this.at, required this.draft});
  final String id;
  final String action;
  final String by;
  final DateTime? at;
  final ArticleDraft draft;
}

/// Vietnamese status stored as `translation.vi`: complete, partial or
/// missing, plus `viOutdated` when the English text changed after a complete
/// translation and the Vietnamese didn't (the Translations page lists it).
Map<String, dynamic> translationStatus(ArticleDraft draft, ArticleDraft? original) {
  String readerText(ArticleDraft a, String lang) => [
        a.title.of(lang),
        a.subtitle.of(lang),
        a.summary.of(lang),
        for (final s in a.sections) ...[s.heading.of(lang), s.body.of(lang)],
      ].join('\n');
  final hasVi = readerText(draft, 'vi').trim().isNotEmpty;
  final vi = isFullyTranslated(draft) ? 'complete' : (hasVi ? 'partial' : 'missing');
  var outdated = false;
  if (original != null && vi != 'missing') {
    final enChanged = readerText(original, 'en') != readerText(draft, 'en');
    final viChanged = readerText(original, 'vi') != readerText(draft, 'vi');
    final wasOutdated = original.passthrough['translation'] is Map &&
        (original.passthrough['translation'] as Map)['viOutdated'] == true;
    outdated = viChanged ? false : (enChanged || wasOutdated);
  }
  return {'vi': vi, 'viOutdated': outdated};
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
    /// Note to the author for "Request changes" and "Reject".
    String? note,
    /// When a scheduled article publishes itself.
    DateTime? scheduledAt,
  }) async {
    final plan = planSave(
      staff: staff,
      action: action,
      current: original?.status,
      publishedAt: original?.publishedAt,
      reviewed: original?.isReviewed ?? false,
      contentChanged: original == null || edited.contentOnly != original.contentOnly,
      schedulable: true,
    );
    if (action == WorkflowAction.schedule && (scheduledAt == null || !scheduledAt.isAfter(DateTime.now()))) {
      throw const WorkflowException('Choose a time in the future.');
    }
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
    // Review notes: set when asking for changes or rejecting, cleared once
    // the author sends it back or it is published.
    if (action.needsNote) {
      doc['reviewNote'] = {
        'text': (note ?? '').trim(),
        'action': action.name,
        'by': staff.uid,
        'at': FieldValue.serverTimestamp(),
      };
    } else if (const {WorkflowAction.submitForReview, WorkflowAction.publish, WorkflowAction.schedule}
        .contains(action)) {
      doc.remove('reviewNote');
    }
    if (plan.status == ContentStatus.scheduled) {
      doc['scheduledAt'] = Timestamp.fromDate(scheduledAt ?? (original?.passthrough['scheduledAt'] as Timestamp).toDate());
    } else {
      doc.remove('scheduledAt');
    }
    doc['translation'] = translationStatus(draft, original);
    final ref = _col.doc(draft.id);
    if (original == null) {
      await createOnly(_db, ref, doc);
    } else {
      await ref.set(doc);
    }
    await _recordRevision(draft.id, doc, staff, action);
    return draft;
  }

  /// Keeps a copy of every save (`articles/{id}/revisions`), for History.
  Future<void> _recordRevision(String id, Map<String, dynamic> doc, Staff staff, WorkflowAction action) async {
    final snapshot = Map<String, dynamic>.of(doc)
      ..removeWhere((_, v) => v is FieldValue)
      ..remove('translation');
    try {
      await _col.doc(id).collection('revisions').add({
        'snapshot': snapshot,
        'action': action.name,
        'by': staff.uid,
        'at': FieldValue.serverTimestamp(),
      });
    } catch (_) {
      // History is a safety net; the save itself already succeeded.
    }
  }

  /// The latest saves of [id], newest first.
  Stream<List<Revision>> watchRevisions(String id, {int limit = 20}) => _col
      .doc(id)
      .collection('revisions')
      .orderBy('at', descending: true)
      .limit(limit)
      .snapshots()
      .map((s) => [
            for (final d in s.docs)
              Revision(
                id: d.id,
                action: d.data()['action'] as String? ?? 'save',
                by: d.data()['by'] as String? ?? '',
                at: (d.data()['at'] as Timestamp?)?.toDate(),
                draft: ArticleCodec.fromDoc(id, Map<String, dynamic>.from(d.data()['snapshot'] as Map? ?? {})),
              ),
          ]);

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
