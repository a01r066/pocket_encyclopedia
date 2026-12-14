import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/firestore/converters.dart';
import '../../../../core/firestore/localized_json.dart';
import '../models/article_model.dart';
import '../models/category_model.dart';

/// Read-only access to editorial content. Throws; the repository maps errors.
///
/// Every article query filters on `status == published` because the security
/// rules only allow reading published articles, and Firestore rejects a query
/// that *could* return documents the rules would deny.
class EncyclopediaRemoteDataSource {
  EncyclopediaRemoteDataSource(this._db, {this.language = 'en'});

  final FirebaseFirestore _db;

  /// Content language: `i18n.<language>` is laid over the English fields
  /// (see [localizedJson]).
  final String language;

  static const categoriesPath = 'categories';
  static const articlesPath = 'articles';

  /// Firestore's limit for `whereIn`.
  static const _whereInLimit = 30;

  CollectionReference<Map<String, dynamic>> get _articles =>
      _db.collection(articlesPath);

  Query<Map<String, dynamic>> get _published =>
      _articles.where('status', isEqualTo: ArticleStatus.published.wire);

  /// Builds an article in [language] from a document snapshot.
  ArticleModel articleFrom(DocumentSnapshot<Map<String, dynamic>> doc) =>
      ArticleModel.fromJson(localizedArticleJson(withId(doc), language));

  /// Builds an article in [language] from stored raw data (offline guides).
  ArticleModel articleFromRaw(Map<String, dynamic> raw) =>
      ArticleModel.fromJson(localizedArticleJson(raw, language));

  Future<List<CategoryModel>> getCategories() async {
    final snap = await _db.collection(categoriesPath).orderBy('order').get();
    return [for (final d in snap.docs) CategoryModel.fromJson(localizedJson(withId(d), language))];
  }

  Future<List<ArticleModel>> getArticlesByCategory(String categoryId) async {
    final snap = await _published
        .where('categoryId', isEqualTo: categoryId)
        .orderBy('title')
        .get();
    return [for (final d in snap.docs) articleFrom(d)];
  }

  /// Published articles in any of [categoryIds] (a subject and its
  /// sub-subjects; at most 30, Firestore's `in` limit), ordered by title.
  Future<List<ArticleModel>> getArticlesByCategories(List<String> categoryIds) async {
    if (categoryIds.length == 1) return getArticlesByCategory(categoryIds.single);
    final snap = await _published
        .where('categoryId', whereIn: categoryIds.take(30).toList())
        .orderBy('title')
        .get();
    return [for (final d in snap.docs) articleFrom(d)];
  }

  /// Published articles with a date, oldest first (Timeline). Articles
  /// without `when.start` are left out by the ordering itself.
  Future<List<ArticleModel>> getDatedArticles({int limit = 500}) async {
    final snap = await _published.orderBy('when.start').limit(limit).get();
    return [for (final d in snap.docs) articleFrom(d)];
  }

  /// Published articles that link to [id] (`connectionIds`), so it can show
  /// the inverse links.
  Future<List<ArticleModel>> getArticlesConnectedTo(String id, {int limit = 50}) async {
    final snap = await _published.where('connectionIds', arrayContains: id).limit(limit).get();
    return [for (final d in snap.docs) articleFrom(d)];
  }

  /// Published articles with a place (Map).
  Future<List<ArticleModel>> getPlacedArticles({int limit = 500}) async {
    final snap = await _published.orderBy('place.lat').limit(limit).get();
    return [for (final d in snap.docs) articleFrom(d)];
  }

  /// Published articles ordered by title (used for the daily rotation).
  Future<List<ArticleModel>> getPublishedArticles({int limit = 200}) async {
    final snap = await _published.orderBy('title').limit(limit).get();
    return [for (final d in snap.docs) articleFrom(d)];
  }

  /// Newest edits first (Explore → Recently updated). Needs the
  /// `articles (status, updatedAt desc)` index.
  Future<List<ArticleModel>> getRecentlyUpdated({int limit = 12}) async {
    final snap = await _published.orderBy('updatedAt', descending: true).limit(limit).get();
    return [for (final d in snap.docs) articleFrom(d)];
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
    final model = articleFrom(doc);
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
        byId[d.id] = articleFrom(d);
      }
    }
    return [for (final id in ids) ?byId[id]];
  }

  /// Published articles among [ids] as JSON-safe raw data with every
  /// language, for saving on the device (field guides).
  Future<List<Map<String, dynamic>>> getRawArticlesByIds(List<String> ids) async {
    final byId = <String, Map<String, dynamic>>{};
    for (var i = 0; i < ids.length; i += _whereInLimit) {
      final chunk = ids.sublist(i, (i + _whereInLimit).clamp(0, ids.length));
      final snap =
          await _published.where(FieldPath.documentId, whereIn: chunk).get();
      for (final d in snap.docs) {
        byId[d.id] = jsonSafe(withId(d))! as Map<String, dynamic>;
      }
    }
    return [for (final id in ids) ?byId[id]];
  }
}
