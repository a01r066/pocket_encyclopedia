import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/firestore/converters.dart';
import '../../../../core/firestore/localized_json.dart';
import '../../../encyclopedia/data/datasources/encyclopedia_remote_datasource.dart';
import '../../../encyclopedia/data/models/article_model.dart';

/// Keyword search on Firestore with `array-contains-any`.
///
/// Good enough for a catalogue of a few thousand articles. When the catalogue
/// or the need for typo tolerance grows, swap this datasource for the
/// Algolia/Typesense Firebase extension — the repository interface stays.
class SearchRemoteDataSource {
  SearchRemoteDataSource(this._db, {this.language = 'en'});

  final FirebaseFirestore _db;

  /// Content language: `i18n.<language>` is laid over the English fields
  /// (see [localizedJson]).
  final String language;

  /// Matches fetched per search. They are ranked on the device (more
  /// matching words first), then shown 20 at a time.
  static const resultLimit = 100;

  Future<List<ArticleModel>> searchArticles(List<String> terms) async {
    if (terms.isEmpty) return const [];
    final snap = await _db
        .collection(EncyclopediaRemoteDataSource.articlesPath)
        .where('status', isEqualTo: ArticleStatus.published.wire)
        .where('searchTerms', arrayContainsAny: terms)
        .limit(resultLimit)
        .get();
    return [for (final d in snap.docs) ArticleModel.fromJson(localizedArticleJson(withId(d), language))];
  }
}
