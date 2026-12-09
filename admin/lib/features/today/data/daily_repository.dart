import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/staff.dart';
import '../../../core/firebase/firebase_providers.dart';
import '../../../core/firestore/staff_write.dart';
import '../domain/daily_entry.dart';
import 'daily_codec.dart';

final dailyRepositoryProvider = Provider((ref) => DailyRepository(ref.watch(firestoreProvider)));

/// Scheduled days of one month, keyed by `yyyy-MM-dd`.
final dailyMonthProvider =
    StreamProvider.family<Map<String, DailyEntry>, DateTime>((ref, month) {
  return ref.watch(dailyRepositoryProvider).watchMonth(month);
});

class DailyRepository {
  DailyRepository(this._db);
  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col => _db.collection('daily');

  Stream<Map<String, DailyEntry>> watchMonth(DateTime month) {
    final first = dateKeyOf(DateTime(month.year, month.month));
    final last = dateKeyOf(DateTime(month.year, month.month + 1, 0));
    return _col
        .where(FieldPath.documentId, isGreaterThanOrEqualTo: first)
        .where(FieldPath.documentId, isLessThanOrEqualTo: last)
        .snapshots()
        .map((s) => {for (final d in s.docs) d.id: DailyCodec.fromDoc(d.id, d.data())});
  }

  Future<void> save(DailyEntry e, Staff staff) =>
      _col.doc(e.dateKey).set(stampedBy(staff, DailyCodec.toDoc(e)));

  Future<void> clear(String dateKey) => _col.doc(dateKey).delete();
}
