import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/staff.dart';
import '../../../core/firebase/firebase_providers.dart';
import '../../../core/firestore/staff_write.dart';
import '../domain/category_draft.dart';
import 'category_codec.dart';

final categoriesRepositoryProvider =
    Provider((ref) => CategoriesRepository(ref.watch(firestoreProvider)));

/// Every category in display order; small enough to keep live.
final categoriesProvider = StreamProvider<List<CategoryDraft>>(
  (ref) => ref.watch(categoriesRepositoryProvider).watchAll(),
);

class CategoriesRepository {
  CategoriesRepository(this._db);
  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col => _db.collection('categories');

  Stream<List<CategoryDraft>> watchAll() => _col.orderBy('order').snapshots().map(
        (s) => [for (final d in s.docs) CategoryCodec.fromDoc(d.id, d.data())],
      );

  Future<void> save(CategoryDraft c, Staff staff, {required bool create}) {
    final doc = stampedBy(staff, CategoryCodec.toDoc(c));
    final ref = _col.doc(c.id);
    return create ? createOnly(_db, ref, doc) : ref.set(doc);
  }

  /// Writes the new display order (positions 10, 20, 30 … leave room).
  Future<void> reorder(List<CategoryDraft> ordered, Staff staff) async {
    final batch = _db.batch();
    for (final (i, c) in ordered.indexed) {
      batch.set(_col.doc(c.id), stampedBy(staff, CategoryCodec.toDoc(c.copyWith(order: (i + 1) * 10))));
    }
    await batch.commit();
  }

  /// Articles that still use [id]; a category in use can't be deleted.
  Future<int> articleCount(String id) async =>
      (await _db.collection('articles').where('categoryId', isEqualTo: id).count().get()).count ?? 0;

  Future<void> delete(String id) => _col.doc(id).delete();
}
