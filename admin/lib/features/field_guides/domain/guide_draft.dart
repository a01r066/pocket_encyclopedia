import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../core/model/content_status.dart';
import '../../../core/model/localized_text.dart';

/// A field guide (`fieldGuides/{id}`): articles readers download together
/// for offline reading in the app.
@immutable
class GuideDraft {
  const GuideDraft({
    required this.id,
    this.title = LocalizedText.empty,
    this.description = LocalizedText.empty,
    this.coverUrl,
    this.articleIds = const [],
    this.free = false,
    this.status = ContentStatus.draft,
    this.order = 0,
    this.version = 1,
    this.publishedAt,
    this.updatedAt,
    this.updatedBy,
    this.otherI18n = const {},
    this.passthrough = const {},
  });

  final String id;
  final LocalizedText title;
  final LocalizedText description;
  final String? coverUrl;
  final List<String> articleIds;

  /// Free guides download without Premium (one or two, as a sample).
  final bool free;
  final ContentStatus status;
  final int order;

  /// Goes up by one whenever the list of articles changes, so readers who
  /// downloaded an older copy are offered an update.
  final int version;
  final Timestamp? publishedAt;
  final Timestamp? updatedAt;
  final String? updatedBy;
  final Map<String, dynamic> otherI18n;
  final Map<String, dynamic> passthrough;

  GuideDraft copyWith({
    String? id,
    LocalizedText? title,
    LocalizedText? description,
    String? coverUrl,
    bool clearCover = false,
    List<String>? articleIds,
    bool? free,
    ContentStatus? status,
    int? order,
    int? version,
    Timestamp? publishedAt,
  }) =>
      GuideDraft(
        id: id ?? this.id,
        title: title ?? this.title,
        description: description ?? this.description,
        coverUrl: clearCover ? null : coverUrl ?? this.coverUrl,
        articleIds: articleIds ?? this.articleIds,
        free: free ?? this.free,
        status: status ?? this.status,
        order: order ?? this.order,
        version: version ?? this.version,
        publishedAt: publishedAt ?? this.publishedAt,
        updatedAt: updatedAt,
        updatedBy: updatedBy,
        otherI18n: otherI18n,
        passthrough: passthrough,
      );

  @override
  bool operator ==(Object other) =>
      other is GuideDraft &&
      other.id == id &&
      other.title == title &&
      other.description == description &&
      other.coverUrl == coverUrl &&
      listEquals(other.articleIds, articleIds) &&
      other.free == free &&
      other.status == status &&
      other.order == order &&
      other.version == version;

  @override
  int get hashCode => Object.hash(
      id, title, description, coverUrl, Object.hashAll(articleIds), free, status, order, version);
}
