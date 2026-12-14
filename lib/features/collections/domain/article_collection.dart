import 'package:flutter/foundation.dart';

/// An editor-made reading list on a theme (`collections/{id}`), read in
/// order. Named ArticleCollection to stay clear of dart:collection.
@immutable
class ArticleCollection {
  const ArticleCollection({
    required this.id,
    required this.title,
    this.description = '',
    this.coverUrl,
    this.articleIds = const [],
  });

  final String id;
  final String title;
  final String description;
  final String? coverUrl;
  final List<String> articleIds;

  /// Builds a collection from localized document data; null when unusable.
  static ArticleCollection? fromJson(Map<String, dynamic> json) {
    final id = json['id'], title = json['title'];
    if (id is! String || title is! String || title.isEmpty) return null;
    final ids = json['articleIds'];
    final cover = json['coverUrl'];
    final description = json['description'];
    return ArticleCollection(
      id: id,
      title: title,
      description: description is String ? description : '',
      coverUrl: cover is String && cover.startsWith('https://') ? cover : null,
      articleIds: ids is List ? [for (final a in ids) if (a is String && a.isNotEmpty) a] : const [],
    );
  }

  /// The first article in [ordered] not yet [finished]; the first one when
  /// all are finished or none started.
  static String? nextToRead(List<String> ordered, bool Function(String id) finished) {
    for (final id in ordered) {
      if (!finished(id)) return id;
    }
    return ordered.firstOrNull;
  }
}

/// A collection saved by the signed-in reader.
@immutable
class SavedCollection {
  const SavedCollection({required this.collectionId, required this.title});
  final String collectionId;
  final String title;
}
