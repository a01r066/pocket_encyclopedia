import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firestore/converters.dart';
import '../../../core/firestore/localized_json.dart';
import '../domain/field_guide.dart';

/// Published guides (`fieldGuides`), filtered on status like articles so the
/// security rules allow the query.
class FieldGuidesRemoteDataSource {
  FieldGuidesRemoteDataSource(this._db, {this.language = 'en'});

  final FirebaseFirestore _db;
  final String language;

  static const path = 'fieldGuides';

  Future<List<FieldGuide>> getGuides() async {
    final snap = await _db
        .collection(path)
        .where('status', isEqualTo: 'published')
        .orderBy('order')
        .get();
    return [
      for (final d in snap.docs)
        ?FieldGuide.fromJson(localizedJson(withId(d), language)),
    ];
  }
}
