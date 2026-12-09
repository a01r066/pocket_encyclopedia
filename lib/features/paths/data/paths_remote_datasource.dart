import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firestore/converters.dart';
import '../../../core/firestore/localized_json.dart';
import '../domain/learning_path.dart';

class PathsRemoteDataSource {
  PathsRemoteDataSource(this._db, {this.language = 'en'});

  final FirebaseFirestore _db;
  final String language;

  static const path = 'paths';

  Future<List<LearningPath>> getPaths() async {
    final snap = await _db
        .collection(path)
        .where('status', isEqualTo: 'published')
        .orderBy('order')
        .get();
    return [for (final d in snap.docs) ?LearningPath.fromJson(localizedJson(withId(d), language))];
  }
}
