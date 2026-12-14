import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../core/auth/staff.dart';
import '../../core/firebase/firebase_providers.dart';
import '../../core/firestore/staff_write.dart';

// Review queue --------------------------------------------------------------

/// Content kinds that go through review, with where their editor lives.
const reviewedCollections = {
  'articles': ('Article', '/articles/edit/'),
  'quizzes': ('Quiz', '/quizzes/edit/'),
  'paths': ('Learning path', '/paths/edit/'),
  'answers': ('Answer', '/answers/edit/'),
  'fieldGuides': ('Field guide', '/guides/edit/'),
  'collections': ('Collection', '/collections/edit/'),
};

class QueueItem {
  const QueueItem({
    required this.collection,
    required this.id,
    required this.title,
    required this.updatedAt,
    required this.updatedBy,
    this.note,
  });
  final String collection;
  final String id;
  final String title;
  final DateTime? updatedAt;
  final String? updatedBy;

  /// Set on drafts sent back with "Request changes".
  final String? note;

  String get kind => reviewedCollections[collection]!.$1;
  String get editPath => '${reviewedCollections[collection]!.$2}$id';

  Duration age(DateTime now) => updatedAt == null ? Duration.zero : now.difference(updatedAt!);
}

QueueItem _item(String col, QueryDocumentSnapshot<Map<String, dynamic>> d) {
  final data = d.data();
  final title = data['title'] ?? data['question'] ?? d.id;
  final note = data['reviewNote'];
  return QueueItem(
    collection: col,
    id: d.id,
    title: title is String ? title : d.id,
    updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    updatedBy: data['updatedBy'] as String?,
    note: note is Map ? note['text'] as String? : null,
  );
}

/// Everything waiting for review (oldest first) and drafts sent back.
final reviewQueueProvider = FutureProvider.autoDispose<({List<QueueItem> waiting, List<QueueItem> sentBack})>((ref) async {
  final db = ref.watch(firestoreProvider);
  final waiting = <QueueItem>[];
  final sentBack = <QueueItem>[];
  for (final col in reviewedCollections.keys) {
    final review = await db.collection(col).where('status', isEqualTo: 'review').get();
    waiting.addAll(review.docs.map((d) => _item(col, d)));
    final drafts = await db.collection(col).where('status', isEqualTo: 'draft').get();
    sentBack.addAll(drafts.docs.where((d) => d.data()['reviewNote'] is Map).map((d) => _item(col, d)));
  }
  int byAge(QueueItem a, QueueItem b) =>
      (a.updatedAt ?? DateTime(2100)).compareTo(b.updatedAt ?? DateTime(2100));
  return (waiting: waiting..sort(byAge), sentBack: sentBack..sort(byAge));
});

// Feedback ----------------------------------------------------------------------

class FeedbackItem {
  const FeedbackItem({
    required this.id,
    required this.articleId,
    required this.articleTitle,
    required this.kind,
    required this.message,
    required this.language,
    required this.status,
    required this.createdAt,
    this.note,
  });
  final String id;
  final String articleId;
  final String articleTitle;
  final String kind;
  final String message;
  final String language;
  final String status;
  final DateTime? createdAt;
  final String? note;

  static FeedbackItem from(QueryDocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data();
    String s(String k) => m[k] is String ? m[k] as String : '';
    return FeedbackItem(
      id: d.id,
      articleId: s('articleId'),
      articleTitle: s('articleTitle'),
      kind: s('kind'),
      message: s('message'),
      language: s('language'),
      status: s('status').isEmpty ? 'new' : s('status'),
      createdAt: (m['createdAt'] as Timestamp?)?.toDate(),
      note: m['note'] as String?,
    );
  }
}

const feedbackStatuses = {
  'new': 'New',
  'in_progress': 'Looking into it',
  'resolved': 'Fixed',
  'dismissed': 'No change needed',
};

const feedbackKinds = {
  'mistake': 'Something is wrong',
  'unclear': 'Hard to understand',
  'picture': 'Problem with a picture',
  'other': 'Something else',
};

final feedbackStatusFilterProvider = StateProvider<String>((ref) => 'new');

final feedbackProvider = StreamProvider.autoDispose<List<FeedbackItem>>((ref) {
  final status = ref.watch(feedbackStatusFilterProvider);
  return ref
      .watch(firestoreProvider)
      .collection('feedback')
      .where('status', isEqualTo: status)
      .orderBy('createdAt', descending: true)
      .limit(200)
      .snapshots()
      .map((s) => [for (final d in s.docs) FeedbackItem.from(d)]);
});

Future<void> setFeedbackStatus(FirebaseFirestore db, Staff staff, String id, String status, {String? note}) =>
    db.collection('feedback').doc(id).update({
      'status': status,
      'note': ?note,
      'handledBy': staff.uid,
      'handledAt': FieldValue.serverTimestamp(),
    });

// Home sections -------------------------------------------------------------------

typedef ExploreChoice = ({String? featuredId, List<String> editorsPickIds});

final exploreChoiceProvider = FutureProvider.autoDispose<ExploreChoice>((ref) async {
  final d = (await ref.watch(firestoreProvider).collection('config').doc('explore').get()).data() ?? {};
  return (
    featuredId: d['featuredId'] is String ? d['featuredId'] as String : null,
    editorsPickIds: [
      if (d['editorsPickIds'] is List)
        for (final e in d['editorsPickIds'] as List)
          if (e is String) e,
    ],
  );
});

Future<void> saveExploreChoice(FirebaseFirestore db, Staff staff, ExploreChoice c) =>
    db.collection('config').doc('explore').set(stampedBy(staff, {
      'featuredId': c.featuredId,
      'editorsPickIds': c.editorsPickIds,
    }));

// Audit log ------------------------------------------------------------------------

final auditProvider = StreamProvider.autoDispose<List<Map<String, dynamic>>>((ref) => ref
    .watch(firestoreProvider)
    .collection('adminAudit')
    .orderBy('at', descending: true)
    .limit(200)
    .snapshots()
    .map((s) => [for (final d in s.docs) {...d.data(), 'id': d.id}]));

// Usage ----------------------------------------------------------------------------

class UsageSummary {
  const UsageSummary({
    required this.days,
    required this.views,
    required this.searches,
    required this.zeroResults,
    required this.topArticles,
    required this.zeroTerms,
  });

  /// Views per day, oldest first.
  final List<(String day, int views)> days;
  final int views;
  final int searches;
  final int zeroResults;
  final List<(String id, int views)> topArticles;
  final List<(String term, int count)> zeroTerms;

  double get zeroRate => searches == 0 ? 0 : zeroResults / searches;
}

String _dayKey(DateTime d) => d.toUtc().toIso8601String().substring(0, 10);

/// The last [days] days of anonymous counts (stats/daily/days, UTC days).
UsageSummary summarizeUsage(List<Map<String, dynamic>> dayDocs, DateTime now, {int days = 7}) {
  final byDay = {for (final d in dayDocs) d['day'] as String? ?? '': d};
  final keys = [for (var i = days - 1; i >= 0; i--) _dayKey(now.subtract(Duration(days: i)))];
  final perArticle = <String, int>{};
  final terms = <String, int>{};
  var views = 0, searches = 0, zero = 0;
  final series = <(String, int)>[];
  int n(Object? v) => v is num ? v.toInt() : 0;
  for (final k in keys) {
    final d = byDay[k] ?? const {};
    series.add((k, n(d['totalViews'])));
    views += n(d['totalViews']);
    searches += n(d['searches']);
    zero += n(d['zeroResults']);
    (d['views'] as Map? ?? {}).forEach((id, v) => perArticle[id as String] = (perArticle[id] ?? 0) + n(v));
    (d['zeroTerms'] as Map? ?? {}).forEach((t, v) => terms[t as String] = (terms[t] ?? 0) + n(v));
  }
  List<(String, int)> top(Map<String, int> m, int k) =>
      ([for (final e in m.entries) (e.key, e.value)]..sort((a, b) => b.$2.compareTo(a.$2))).take(k).toList();
  return UsageSummary(
    days: series,
    views: views,
    searches: searches,
    zeroResults: zero,
    topArticles: top(perArticle, 8),
    zeroTerms: top(terms, 10),
  );
}

final usageProvider = FutureProvider.autoDispose<UsageSummary>((ref) async {
  final now = DateTime.now();
  final snap = await ref
      .watch(firestoreProvider)
      .collection('stats')
      .doc('daily')
      .collection('days')
      .where('day', isGreaterThanOrEqualTo: _dayKey(now.subtract(const Duration(days: 6))))
      .get();
  return summarizeUsage([for (final d in snap.docs) d.data()], now);
});

// Translations ---------------------------------------------------------------------

class TranslationRow {
  const TranslationRow({
    required this.id,
    required this.title,
    required this.status,
    required this.vi,
    required this.viOutdated,
    required this.updatedAt,
  });
  final String id;
  final String title;
  final String status;

  /// complete, partial or missing (written by the editor on every save);
  /// unknown for articles not saved since this was added.
  final String vi;
  final bool viOutdated;
  final DateTime? updatedAt;

  /// Needs a translator: not complete, or complete but older than the English.
  bool get needsWork => vi != 'complete' || viOutdated;
}

TranslationRow translationRow(String id, Map<String, dynamic> d) {
  final t = d['translation'] is Map ? d['translation'] as Map : const {};
  final title = d['title'];
  return TranslationRow(
    id: id,
    title: title is String ? title : (title is Map && title['en'] is String ? title['en'] as String : id),
    status: d['status'] as String? ?? 'draft',
    vi: t['vi'] is String ? t['vi'] as String : 'unknown',
    viOutdated: t['viOutdated'] == true,
    updatedAt: (d['updatedAt'] as Timestamp?)?.toDate(),
  );
}

final translationsOnlyNeedingWorkProvider = StateProvider<bool>((ref) => true);

final translationsProvider = FutureProvider.autoDispose<List<TranslationRow>>((ref) async {
  final snap = await ref
      .watch(firestoreProvider)
      .collection('articles')
      .orderBy('updatedAt', descending: true)
      .limit(500)
      .get();
  return [for (final d in snap.docs) translationRow(d.id, d.data())];
});
