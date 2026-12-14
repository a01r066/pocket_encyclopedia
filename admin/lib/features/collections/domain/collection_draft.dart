import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../core/model/content_status.dart';
import '../../../core/model/localized_text.dart';

/// A curated collection (`collections/{id}`): an ordered reading list on a
/// theme, shown on Explore and saved by readers.
@immutable
class CollectionDraft {
  const CollectionDraft({
    required this.id,
    this.title = LocalizedText.empty,
    this.description = LocalizedText.empty,
    this.coverUrl,
    this.articleIds = const [],
    this.status = ContentStatus.draft,
    this.order = 0,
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

  final ContentStatus status;
  final int order;

  final Timestamp? publishedAt;
  final Timestamp? updatedAt;
  final String? updatedBy;
  final Map<String, dynamic> otherI18n;
  final Map<String, dynamic> passthrough;

  CollectionDraft copyWith({
    String? id,
    LocalizedText? title,
    LocalizedText? description,
    String? coverUrl,
    bool clearCover = false,
    List<String>? articleIds,
    ContentStatus? status,
    int? order,
    Timestamp? publishedAt,
  }) =>
      CollectionDraft(
        id: id ?? this.id,
        title: title ?? this.title,
        description: description ?? this.description,
        coverUrl: clearCover ? null : coverUrl ?? this.coverUrl,
        articleIds: articleIds ?? this.articleIds,
        status: status ?? this.status,
        order: order ?? this.order,
        publishedAt: publishedAt ?? this.publishedAt,
        updatedAt: updatedAt,
        updatedBy: updatedBy,
        otherI18n: otherI18n,
        passthrough: passthrough,
      );

  @override
  bool operator ==(Object other) =>
      other is CollectionDraft &&
      other.id == id &&
      other.title == title &&
      other.description == description &&
      other.coverUrl == coverUrl &&
      listEquals(other.articleIds, articleIds) &&
      other.status == status &&
      other.order == order;

  @override
  int get hashCode => Object.hash(
      id, title, description, coverUrl, Object.hashAll(articleIds), status, order);
}
