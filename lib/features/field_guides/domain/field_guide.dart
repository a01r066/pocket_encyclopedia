import 'package:flutter/foundation.dart';

/// A themed set of articles readers can download for offline use
/// (`fieldGuides/{id}`).
@immutable
class FieldGuide {
  const FieldGuide({
    required this.id,
    required this.title,
    this.description = '',
    this.coverUrl,
    this.articleIds = const [],
    this.free = false,
    this.version = 1,
  });

  final String id;
  final String title;
  final String description;
  final String? coverUrl;
  final List<String> articleIds;

  /// Free guides download without Premium (a sample of what it offers).
  final bool free;

  /// Bumped by editors when the guide's articles change, so readers can
  /// update their copy.
  final int version;

  /// Builds a guide from localized document data; null when unusable.
  static FieldGuide? fromJson(Map<String, dynamic> json) {
    final id = json['id'], title = json['title'];
    if (id is! String || title is! String || title.isEmpty) return null;
    final ids = json['articleIds'];
    final version = json['version'];
    final cover = json['coverUrl'];
    final description = json['description'];
    return FieldGuide(
      id: id,
      title: title,
      description: description is String ? description : '',
      coverUrl: cover is String && cover.isNotEmpty ? cover : null,
      articleIds: ids is List ? [for (final a in ids) if (a is String) a] : const [],
      free: json['free'] == true,
      version: version is int && version > 0 ? version : 1,
    );
  }
}

/// A guide saved on this device.
@immutable
class SavedGuide {
  const SavedGuide({
    required this.id,
    required this.title,
    this.description = '',
    required this.version,
    required this.free,
    required this.articleIds,
    required this.imageUrls,
    required this.savedAt,
  });

  final String id;

  /// In the language it was downloaded in, for showing it offline.
  final String title;
  final String description;
  final int version;
  final bool free;

  /// Articles actually saved (unpublished ones are skipped).
  final List<String> articleIds;
  final List<String> imageUrls;
  final DateTime savedAt;

  /// Whether this saved copy is older than the guide now published.
  bool isOlderThan(FieldGuide guide) => version < guide.version;

  Map<String, Object> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'version': version,
        'free': free,
        'articleIds': articleIds,
        'imageUrls': imageUrls,
        'savedAt': savedAt.toUtc().toIso8601String(),
      };

  static SavedGuide? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'], version = json['version'], title = json['title'];
    final saved = DateTime.tryParse('${json['savedAt']}');
    if (id is! String || version is! int || saved == null) return null;
    final description = json['description'];
    List<String> strings(Object? v) => v is List ? [for (final s in v) if (s is String) s] : [];
    return SavedGuide(
      id: id,
      title: title is String ? title : id,
      description: description is String ? description : '',
      version: version,
      free: json['free'] == true,
      articleIds: strings(json['articleIds']),
      imageUrls: strings(json['imageUrls']),
      savedAt: saved,
    );
  }
}
