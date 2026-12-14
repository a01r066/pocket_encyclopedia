import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../../core/riverpod/cache_for.dart';
import '../../../../core/typedefs/typedefs.dart';
import '../../../encyclopedia/domain/entities/article.dart';
import '../../../encyclopedia/domain/entities/category.dart';
import '../../../encyclopedia/presentation/providers/encyclopedia_providers.dart';

/// Published articles with a date (Timeline), oldest first.
final datedArticlesProvider = FutureProvider.autoDispose<List<Article>>((ref) async {
  final list = (await ref.watch(encyclopediaRepositoryProvider).getDatedArticles()).getOrThrow();
  // A malformed date parses to null; leave those out.
  list.retainWhere((a) => a.when != null);
  ref.cacheFor(const Duration(minutes: 5));
  return list;
});

/// Published articles with a place (Map).
final placedArticlesProvider = FutureProvider.autoDispose<List<Article>>((ref) async {
  final list = (await ref.watch(encyclopediaRepositoryProvider).getPlacedArticles()).getOrThrow();
  // Coordinates out of range parse to null; leave those out.
  list.retainWhere((a) => a.place != null);
  ref.cacheFor(const Duration(minutes: 5));
  return list;
});

/// Subject chosen on the Timeline or Map (top-level id); null shows all.
final atlasSubjectProvider = StateProvider.autoDispose<String?>((ref) => null);

/// [articles] in the chosen top-level subject (sub-subjects included).
List<Article> inSubject(List<Article> articles, String? subject, List<Category> tree) => subject == null
    ? articles
    : [
        for (final a in articles)
          if (tree.rootOf(a.categoryId) == subject) a,
      ];

/// The world outline (assets/maps/land_110m.json): rings of lng, lat pairs.
final landRingsProvider = FutureProvider<List<List<double>>>((ref) async {
  final raw = jsonDecode(await rootBundle.loadString('assets/maps/land_110m.json')) as Map<String, dynamic>;
  return [
    for (final ring in raw['rings'] as List) [for (final v in ring as List) (v as num).toDouble()],
  ];
});
