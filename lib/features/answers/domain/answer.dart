import 'package:flutter/foundation.dart';

import '../../search/domain/entities/search_query.dart';

/// A short, editor-written answer to a question readers ask
/// (`answers/{id}`), pointing to the article that explains it.
@immutable
class Answer {
  const Answer({
    required this.id,
    required this.question,
    required this.answer,
    required this.articleId,
    this.juniorAnswer,
    this.searchTerms = const [],
  });

  final String id;
  final String question;

  /// Two or three sentences.
  final String answer;

  /// The same answer for younger readers, when written.
  final String? juniorAnswer;
  final String articleId;
  final List<String> searchTerms;

  static Answer? fromJson(Map<String, dynamic> json) {
    final id = json['id'], question = json['question'], answer = json['answer'];
    final articleId = json['articleId'];
    if (id is! String || question is! String || answer is! String || articleId is! String) {
      return null;
    }
    if (question.isEmpty || answer.isEmpty || articleId.isEmpty) return null;
    final junior = json['juniorAnswer'];
    final terms = json['searchTerms'];
    return Answer(
      id: id,
      question: question,
      answer: answer,
      articleId: articleId,
      juniorAnswer: junior is String && junior.isNotEmpty ? junior : null,
      searchTerms: terms is List ? [for (final t in terms) if (t is String) t] : const [],
    );
  }

  /// The answer that fits [query] best, or null. It needs at least two of
  /// the query's keywords (one when the query has only one), so "volcano"
  /// alone shows articles, not an answer.
  static Answer? bestFor(SearchQuery query, List<Answer> candidates) {
    if (query.terms.length < 2 && !query.looksLikeQuestion) return null;
    final need = query.terms.length < 2 ? 1 : 2;
    Answer? best;
    var bestScore = 0.0;
    for (final a in candidates) {
      final terms = a.searchTerms.toSet();
      final hits = query.terms.where(terms.contains).length;
      if (hits < need) continue;
      // Prefer answers whose own keywords the query covers best.
      final score = hits + hits / (terms.isEmpty ? 1 : terms.length);
      if (score > bestScore) {
        best = a;
        bestScore = score;
      }
    }
    return best;
  }
}
