import 'package:flutter/foundation.dart';

/// Explore sections that list articles. The wire value is the URL segment
/// (`/explore/featured` …), so links stay stable.
enum ExploreSection {
  featured('featured'),
  trending('trending'),
  recentlyUpdated('recently-updated'),
  editorsPicks('editors-picks');

  const ExploreSection(this.wire);
  final String wire;

  static ExploreSection? fromWire(String? wire) =>
      values.where((s) => s.wire == wire).firstOrNull;
}

/// What admins chose for Explore (`config/explore`).
@immutable
class ExploreConfig {
  const ExploreConfig({this.featuredId, this.editorsPickIds = const []});

  final String? featuredId;
  final List<String> editorsPickIds;

  static const empty = ExploreConfig();

  factory ExploreConfig.fromJson(Map<String, dynamic>? json) {
    if (json == null) return empty;
    final featured = json['featuredId'];
    final picks = json['editorsPickIds'];
    return ExploreConfig(
      featuredId: featured is String && featured.isNotEmpty ? featured : null,
      editorsPickIds: [
        if (picks is List)
          for (final p in picks)
            if (p is String && p.isNotEmpty) p,
      ],
    );
  }
}
