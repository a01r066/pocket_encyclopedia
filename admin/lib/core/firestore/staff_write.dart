import 'package:cloud_firestore/cloud_firestore.dart';

import '../auth/staff.dart';

/// Adds the author stamp every staff write must carry (see `stamped()` in
/// firebase/firestore.rules).
Map<String, dynamic> stampedBy(Staff staff, Map<String, dynamic> doc) => {
      ...doc,
      'updatedAt': FieldValue.serverTimestamp(),
      'updatedBy': staff.uid,
    };

/// Thrown when creating a document whose id is taken.
class IdTakenException implements Exception {
  const IdTakenException(this.id);
  final String id;
  @override
  String toString() => '"$id" is already used. Choose another id.';
}

/// Creates [ref] with [data], failing if it already exists.
Future<void> createOnly(
  FirebaseFirestore db,
  DocumentReference<Map<String, dynamic>> ref,
  Map<String, dynamic> data,
) =>
    db.runTransaction((tx) async {
      final existing = await tx.get(ref);
      if (existing.exists) throw IdTakenException(ref.id);
      tx.set(ref, data);
    });

/// Splits [ids] into chunks small enough for a `whereIn` query.
Iterable<List<String>> chunks(List<String> ids, [int size = 30]) sync* {
  for (var i = 0; i < ids.length; i += size) {
    yield ids.sublist(i, i + size > ids.length ? ids.length : i + size);
  }
}
