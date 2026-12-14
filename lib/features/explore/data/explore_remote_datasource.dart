import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/explore_models.dart';

/// Reads the admin-chosen Explore sections and the trending list. Both are
/// single documents; missing documents mean "nothing chosen yet".
class ExploreRemoteDataSource {
  ExploreRemoteDataSource(this._db);

  final FirebaseFirestore _db;

  Future<ExploreConfig> getConfig() async {
    final snap = await _db.collection('config').doc('explore').get();
    return ExploreConfig.fromJson(snap.data());
  }

  /// Article ids most read this week, written daily by a Cloud Function from
  /// aggregate counts (no user data). Empty until there is enough reading.
  Future<List<String>> getTrendingIds() async {
    final snap = await _db.collection('stats').doc('trending').get();
    final ids = snap.data()?['articleIds'];
    return [
      if (ids is List)
        for (final id in ids)
          if (id is String && id.isNotEmpty) id,
    ];
  }
}
