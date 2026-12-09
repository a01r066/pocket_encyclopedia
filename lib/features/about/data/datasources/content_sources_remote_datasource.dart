import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/firestore/converters.dart';
import '../../../../core/firestore/localized_json.dart';
import '../models/content_source_model.dart';

class ContentSourcesRemoteDataSource {
  ContentSourcesRemoteDataSource(this._db, {this.language = 'en'});

  final FirebaseFirestore _db;

  /// Content language: `i18n.<language>` is laid over the English fields.
  final String language;

  static const path = 'contentSources';

  Future<List<ContentSourceModel>> getContentSources() async {
    final snap = await _db.collection(path).get();
    final models = [
      for (final d in snap.docs)
        ContentSourceModel.fromJson(localizedJson(withId(d), language)),
    ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return models;
  }
}
