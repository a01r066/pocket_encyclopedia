import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/staff.dart';
import '../../../core/firebase/firebase_providers.dart';
import '../../../core/firestore/staff_write.dart';
import '../domain/content_source_draft.dart';
import 'source_codec.dart';

final sourcesRepositoryProvider = Provider(
  (ref) => SourcesRepository(ref.watch(firestoreProvider), () => ref.read(functionsProvider)),
);

final contentSourcesProvider = StreamProvider<List<ContentSourceDraft>>(
  (ref) => ref.watch(sourcesRepositoryProvider).watchSources(),
);

final contentPackagesProvider = StreamProvider<List<ContentPackage>>(
  (ref) => ref.watch(sourcesRepositoryProvider).watchPackages(),
);

class SourcesRepository {
  SourcesRepository(this._db, this._functions);
  final FirebaseFirestore _db;
  final FirebaseFunctions Function() _functions;

  Stream<List<ContentSourceDraft>> watchSources() => _db.collection('contentSources').snapshots().map(
        (s) => [for (final d in s.docs) SourceCodec.fromDoc(d.id, d.data())]
          ..sort((a, b) => a.name.en.toLowerCase().compareTo(b.name.en.toLowerCase())),
      );

  Stream<List<ContentPackage>> watchPackages() => _db
      .collection('contentPackages')
      .orderBy('importedAt', descending: true)
      .snapshots()
      .map((s) => [for (final d in s.docs) SourceCodec.packageFromDoc(d.id, d.data())]);

  Future<void> saveSource(ContentSourceDraft s, Staff staff, {required bool create}) {
    final ref = _db.collection('contentSources').doc(s.id);
    final doc = stampedBy(staff, SourceCodec.toDoc(s));
    return create ? createOnly(_db, ref, doc) : ref.set(doc);
  }

  /// Removes everything a package imported (Cloud Function, admins only).
  Future<Map<String, dynamic>> removePackage(String packageId) async {
    final result = await _functions().httpsCallable('adminRemovePackage').call({'packageId': packageId});
    return Map<String, dynamic>.from(result.data as Map);
  }
}
