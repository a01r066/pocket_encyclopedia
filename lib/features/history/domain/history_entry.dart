import 'package:flutter/foundation.dart';

/// One article in the reading history: where the reader got to and when.
@immutable
class HistoryEntry {
  const HistoryEntry({
    required this.articleId,
    required this.title,
    required this.categoryId,
    required this.progress,
    required this.language,
    required this.readAt,
  });

  final String articleId;
  final String title;
  final String categoryId;

  /// Scroll position through the article, 0–1.
  final double progress;

  /// Content language it was read in ('en' or 'vi').
  final String language;
  final DateTime readAt;

  /// Read to the end (the same 90% that counts for streaks).
  bool get finished => progress >= 0.9;

  /// Worth offering "continue where you left off".
  bool get resumable => progress >= 0.05 && !finished;

  HistoryEntry copyWith({double? progress, DateTime? readAt, String? title, String? language}) => HistoryEntry(
    articleId: articleId,
    title: title ?? this.title,
    categoryId: categoryId,
    progress: progress ?? this.progress,
    language: language ?? this.language,
    readAt: readAt ?? this.readAt,
  );

  Map<String, dynamic> toJson() => {
    'articleId': articleId,
    'title': title,
    'categoryId': categoryId,
    'progress': progress,
    'language': language,
    'readAt': readAt.millisecondsSinceEpoch,
  };

  static HistoryEntry? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['articleId'], title = json['title'], cat = json['categoryId'];
    final progress = json['progress'], lang = json['language'], at = json['readAt'];
    final DateTime? readAt = switch (at) {
      int ms => DateTime.fromMillisecondsSinceEpoch(ms),
      DateTime d => d,
      _ => null,
    };
    if (id is! String || id.isEmpty || title is! String || cat is! String || readAt == null) return null;
    return HistoryEntry(
      articleId: id,
      title: title,
      categoryId: cat,
      progress: progress is num ? progress.toDouble().clamp(0, 1) : 0,
      language: lang == 'vi' ? 'vi' : 'en',
      readAt: readAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is HistoryEntry &&
      other.articleId == articleId &&
      other.title == title &&
      other.categoryId == categoryId &&
      other.progress == progress &&
      other.language == language &&
      other.readAt.isAtSameMomentAs(readAt);

  @override
  int get hashCode =>
      Object.hash(articleId, title, categoryId, progress, language, readAt.millisecondsSinceEpoch);
}

/// Newest entry per article from all [sources], newest first, at most [limit].
/// This is the conflict rule for devices that read the same article: the
/// most recent reading wins (ties keep the furthest position).
List<HistoryEntry> mergeHistory(Iterable<Iterable<HistoryEntry>> sources, {int limit = 100}) {
  final byId = <String, HistoryEntry>{};
  for (final source in sources) {
    for (final e in source) {
      final have = byId[e.articleId];
      if (have == null ||
          e.readAt.isAfter(have.readAt) ||
          (e.readAt.isAtSameMomentAs(have.readAt) && e.progress > have.progress)) {
        byId[e.articleId] = e;
      }
    }
  }
  final list = byId.values.toList()..sort((a, b) => b.readAt.compareTo(a.readAt));
  return list.length > limit ? list.sublist(0, limit) : list;
}
