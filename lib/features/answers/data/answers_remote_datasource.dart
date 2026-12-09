import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firestore/converters.dart';
import '../../../core/firestore/localized_json.dart';
import '../domain/answer.dart';

/// Published answers whose keywords overlap a search.
class AnswersRemoteDataSource {
  AnswersRemoteDataSource(this._db, {this.language = 'en'});

  final FirebaseFirestore _db;
  final String language;

  static const path = 'answers';

  Future<List<Answer>> candidates(List<String> terms) async {
    if (terms.isEmpty) return const [];
    final snap = await _db
        .collection(path)
        .where('status', isEqualTo: 'published')
        .where('searchTerms', arrayContainsAny: terms.take(10).toList())
        .limit(20)
        .get();
    return [for (final d in snap.docs) ?Answer.fromJson(localizedJson(withId(d), language))];
  }
}
