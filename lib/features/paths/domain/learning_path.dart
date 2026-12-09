import 'package:flutter/foundation.dart';

@immutable
class PathStep {
  const PathStep({required this.articleId, this.note = ''});

  final String articleId;

  /// Why this step matters, in a sentence ("Start with what's under your
  /// feet").
  final String note;
}

/// A short, ordered trail of articles on one theme (`paths/{id}`), ending
/// with an optional quiz.
@immutable
class LearningPath {
  const LearningPath({
    required this.id,
    required this.title,
    this.description = '',
    this.categoryId,
    this.steps = const [],
    this.quizId,
    this.free = false,
  });

  final String id;
  final String title;
  final String description;

  /// For the colour and icon.
  final String? categoryId;
  final List<PathStep> steps;
  final String? quizId;

  /// Free paths are open to everyone; the rest need Premium.
  final bool free;

  static LearningPath? fromJson(Map<String, dynamic> json) {
    final id = json['id'], title = json['title'];
    if (id is! String || title is! String || title.isEmpty) return null;
    final rawSteps = json['steps'];
    final steps = [
      if (rawSteps is List)
        for (final s in rawSteps)
          if (s is Map && s['articleId'] is String && (s['articleId'] as String).isNotEmpty)
            PathStep(
              articleId: s['articleId'] as String,
              note: s['note'] is String ? s['note'] as String : '',
            ),
    ];
    if (steps.isEmpty) return null;
    String? str(Object? v) => v is String && v.isNotEmpty ? v : null;
    return LearningPath(
      id: id,
      title: title,
      description: str(json['description']) ?? '',
      categoryId: str(json['categoryId']),
      steps: steps,
      quizId: str(json['quizId']),
      free: json['free'] == true,
    );
  }

  /// How far a reader who has finished [finished] articles is along.
  PathProgress progressFor(Set<String> finished) {
    final done = [for (final s in steps) finished.contains(s.articleId)];
    final next = done.indexOf(false);
    return PathProgress(done: done, nextIndex: next < 0 ? null : next);
  }
}

@immutable
class PathProgress {
  const PathProgress({required this.done, this.nextIndex});

  /// Per step, in order.
  final List<bool> done;

  /// The first step not read yet; null when all are.
  final int? nextIndex;

  int get doneCount => done.where((d) => d).length;
  int get total => done.length;
  bool get complete => total > 0 && doneCount == total;
  bool get started => doneCount > 0;
  double get fraction => total == 0 ? 0 : doneCount / total;
}
