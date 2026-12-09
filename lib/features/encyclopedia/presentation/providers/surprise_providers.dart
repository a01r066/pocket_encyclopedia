import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/typedefs/typedefs.dart';
import 'encyclopedia_providers.dart';

/// Ids of published articles to pick from. Read once and reused; [SurpriseMe]
/// refreshes it after [SurpriseMe.poolMaxAge].
final surprisePoolProvider = FutureProvider<List<String>>((ref) async {
  final articles =
      (await ref.watch(encyclopediaRepositoryProvider).getPublishedArticles())
          .getOrThrow();
  return [for (final a in articles) a.id];
});

final randomProvider = Provider<Random>((ref) => Random());

/// Picks a random published article: never the current one, and not one of
/// the last few picks, so every press shows something new.
class SurpriseMe {
  SurpriseMe(this._ref);

  final Ref _ref;
  final _recent = <String>[];
  DateTime? _fetchedAt;

  static const poolMaxAge = Duration(minutes: 10);
  static const _remember = 5;

  /// A random article id, or null when there's nothing else to show.
  Future<String?> pick({String? currentId}) async {
    final now = DateTime.now();
    if (_fetchedAt == null || now.difference(_fetchedAt!) > poolMaxAge) {
      if (_fetchedAt != null) _ref.invalidate(surprisePoolProvider);
      _fetchedAt = now;
    }
    final List<String> pool;
    try {
      pool = await _ref.read(surprisePoolProvider.future);
    } catch (_) {
      // Try again on the next press instead of remembering the failure.
      _ref.invalidate(surprisePoolProvider);
      _fetchedAt = null;
      rethrow;
    }
    var options = [
      for (final id in pool)
        if (id != currentId && !_recent.contains(id)) id,
    ];
    if (options.isEmpty) {
      options = [
        for (final id in pool)
          if (id != currentId) id,
      ];
    }
    if (options.isEmpty) return null;
    final id = options[_ref.read(randomProvider).nextInt(options.length)];
    _recent.add(id);
    if (_recent.length > _remember) _recent.removeAt(0);
    return id;
  }
}

final surpriseMeProvider = Provider<SurpriseMe>((ref) => SurpriseMe(ref));
