import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/firestore/converters.dart';
import '../models/article_model.dart';
import '../models/category_model.dart';

/// Read-only access to editorial content. Throws; the repository maps errors.
///
/// Every article query filters on `status == published` because the security
/// rules only allow reading published articles, and Firestore rejects a query
/// that *could* return documents the rules would deny.
class EncyclopediaRemoteDataSource {
  EncyclopediaRemoteDataSource(this._db);

  final FirebaseFirestore _db;

  static const categoriesPath = 'categories';
  static const articlesPath = 'articles';

  /// Firestore's limit for `whereIn`.
  static const _whereInLimit = 30;

  CollectionReference<Map<String, dynamic>> get _articles =>
      _db.collection(articlesPath);

  Query<Map<String, dynamic>> get _published =>
      _articles.where('status', isEqualTo: ArticleStatus.published.wire);

  Future<List<CategoryModel>> getCategories() async {
    final snap = await _db.collection(categoriesPath).orderBy('order').get();
    return [for (final d in snap.docs) CategoryModel.fromJson(withId(d))];
  }

  Future<List<ArticleModel>> getArticlesByCategory(String categoryId) async {
    final snap = await _published
        .where('categoryId', isEqualTo: categoryId)
        .orderBy('title')
        .get();
    return [for (final d in snap.docs) ArticleModel.fromJson(withId(d))];
  }

  /// Published articles ordered by title (used for the daily rotation).
  Future<List<ArticleModel>> getPublishedArticles({int limit = 200}) async {
    final snap = await _published.orderBy('title').limit(limit).get();
    return [for (final d in snap.docs) ArticleModel.fromJson(withId(d))];
  }

  Future<ArticleModel> getArticle(String id) async {
    final DocumentSnapshot<Map<String, dynamic>> doc;
    try {
      doc = await _articles.doc(id).get();
    } on FirebaseException catch (e) {
      // Rules deny reads of missing or unpublished docs; to a reader that
      // simply means "not available".
      if (e.code == 'permission-denied') throw NotFoundException('article $id');
      rethrow;
    }
    if (!doc.exists) throw NotFoundException('article $id');
    final model = ArticleModel.fromJson(withId(doc));
    if (model.statusValue != ArticleStatus.published) {
      throw NotFoundException('article $id');
    }
    return model;
  }

  /// Published articles among [ids], in the order given. Missing ids are
  /// skipped silently (a related link may point at an unpublished draft).
  Future<List<ArticleModel>> getArticlesByIds(List<String> ids) async {
    if (ids.isEmpty) return const [];
    final byId = <String, ArticleModel>{};
    for (var i = 0; i < ids.length; i += _whereInLimit) {
      final chunk = ids.sublist(i, (i + _whereInLimit).clamp(0, ids.length));
      final snap =
          await _published.where(FieldPath.documentId, whereIn: chunk).get();
      for (final d in snap.docs) {
        byId[d.id] = ArticleModel.fromJson(withId(d));
      }
    }
    return [for (final id in ids) ?byId[id]];
  }
}
