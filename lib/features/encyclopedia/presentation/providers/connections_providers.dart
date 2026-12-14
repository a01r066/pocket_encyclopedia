import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/riverpod/cache_for.dart';
import '../../../../core/typedefs/typedefs.dart';
import '../../../history/presentation/providers/history_providers.dart';
import '../../domain/entities/article.dart';
import 'encyclopedia_providers.dart';

/// One link as seen from an article: what kind, and to which article.
typedef Linked = (ConnectionType, Article);

/// Links set on [article] plus inverse links from articles that point at
/// it, each article once per kind; unpublished or missing ones are dropped.
List<Linked> mergeConnections(Article article, List<Article> targets, List<Article> pointingHere) {
  final byId = {for (final t in targets) t.id: t};
  final seen = <(ConnectionType, String)>{};
  final out = <Linked>[];
  void add(ConnectionType type, Article other) {
    if (other.id == article.id) return;
    if (seen.add((type, other.id))) out.add((type, other));
  }

  for (final c in article.connections) {
    if (byId[c.articleId] case final other?) add(c.type, other);
  }
  for (final other in pointingHere) {
    for (final c in other.connections) {
      if (c.articleId == article.id) add(c.type.inverse, other);
    }
  }
  return out;
}

/// How [id] connects to other articles (EP-032).
final connectionsProvider = FutureProvider.autoDispose.family<List<Linked>, String>((ref, id) async {
  final article = await ref.watch(articleProvider(id).future);
  final repo = ref.watch(encyclopediaRepositoryProvider);
  final ids = {for (final c in article.connections) c.articleId}.toList();
  final targets = ids.isEmpty ? const <Article>[] : (await repo.getArticlesByIds(ids)).getOrThrow();
  // The inverse side is a bonus: if it can't load, show the links we have.
  final pointing = (await repo.getArticlesConnectedTo(id)).fold((_) => const <Article>[], (list) => list);
  ref.cacheFor(const Duration(minutes: 5));
  return mergeConnections(article, targets, pointing);
});

/// "Because you read …" on Discover (EP-037): the latest article read, and
/// up to six unread ones linked to it, its related articles first, then its
/// connections, then the rest of its subject. Null with no history or
/// nothing new to suggest.
final becauseYouReadProvider = FutureProvider.autoDispose<(String, List<Article>)?>((ref) async {
  final history = ref.watch(historyProvider);
  if (history.isEmpty) return null;
  final latest = history.first;
  final read = {for (final e in history) e.articleId};
  final related = await ref.watch(relatedArticlesProvider(latest.articleId).future);
  final linked = await ref.watch(connectionsProvider(latest.articleId).future);
  final out = <Article>[];
  final seen = <String>{};
  for (final a in [...related.take(3), for (final (_, a) in linked) a, ...related.skip(3)]) {
    if (out.length >= 6) break;
    if (!read.contains(a.id) && seen.add(a.id)) out.add(a);
  }
  return out.isEmpty ? null : (latest.title, out);
});
