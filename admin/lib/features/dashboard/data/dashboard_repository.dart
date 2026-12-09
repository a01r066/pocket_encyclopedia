import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../../../core/model/content_status.dart';
import '../../articles/data/article_codec.dart';
import '../../articles/domain/article_draft.dart';
import '../../today/domain/daily_entry.dart';

class DashboardStats {
  const DashboardStats({
    required this.articles,
    required this.unreviewedPublished,
    required this.quizzes,
    required this.categories,
    required this.scheduledNext14,
    required this.waitingForReview,
    required this.recentlyChanged,
  });

  final Map<ContentStatus, int> articles;
  final int unreviewedPublished;
  final int quizzes;
  final int categories;
  final int scheduledNext14;
  final List<ArticleDraft> waitingForReview;
  final List<ArticleDraft> recentlyChanged;
}

final dashboardProvider = FutureProvider.autoDispose<DashboardStats>((ref) async {
  final db = ref.watch(firestoreProvider);
  Future<int> count(Query<Map<String, dynamic>> q) async => (await q.count().get()).count ?? 0;
  final articles = db.collection('articles');
  final today = DateTime.now();
  final results = await Future.wait([
    for (final s in ContentStatus.values) count(articles.where('status', isEqualTo: s.name)),
    count(articles.where('status', isEqualTo: 'published').where('reviewedAt', isNull: true)),
    count(db.collection('quizzes')),
    count(db.collection('categories')),
    count(db
        .collection('daily')
        .where(FieldPath.documentId, isGreaterThanOrEqualTo: dateKeyOf(today))
        .where(FieldPath.documentId, isLessThan: dateKeyOf(today.add(const Duration(days: 14))))),
  ]);
  List<ArticleDraft> docs(QuerySnapshot<Map<String, dynamic>> s) =>
      [for (final d in s.docs) ArticleCodec.fromDoc(d.id, d.data())];
  final review = await articles
      .where('status', isEqualTo: 'review')
      .orderBy('updatedAt', descending: true)
      .limit(10)
      .get();
  final recent = await articles.orderBy('updatedAt', descending: true).limit(10).get();
  final n = ContentStatus.values.length;
  return DashboardStats(
    articles: {for (final (i, s) in ContentStatus.values.indexed) s: results[i]},
    unreviewedPublished: results[n],
    quizzes: results[n + 1],
    categories: results[n + 2],
    scheduledNext14: results[n + 3],
    waitingForReview: docs(review),
    recentlyChanged: docs(recent),
  );
});
