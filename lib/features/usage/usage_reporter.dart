import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/locale/content_language.dart';

/// Counts how often articles are opened and how often searches find
/// nothing, and sends the totals in small anonymous batches (no account,
/// device or advertising id; search words only when nothing was found, one
/// word at a time). Feeds Explore → Trending and the admin dashboard.
class UsageReporter {
  UsageReporter({required this.send, required this.language, this.batchSize = 20}) {
    _lifecycle = AppLifecycleListener(onHide: flush, onPause: flush, onDetach: flush);
  }

  /// Delivers one batch (the `logUsage` Cloud Function in the app).
  final Future<void> Function(Map<String, dynamic> batch) send;
  final String Function() language;
  final int batchSize;

  late final AppLifecycleListener _lifecycle;
  final _views = <String, int>{};
  final _zeroTerms = <String>{};
  int _searches = 0;
  int _zeroResults = 0;
  int _events = 0;

  static String get platform => kIsWeb
      ? 'web'
      : switch (defaultTargetPlatform) {
          TargetPlatform.iOS => 'ios',
          TargetPlatform.android => 'android',
          _ => 'other',
        };

  void articleOpened(String articleId) {
    _views[articleId] = (_views[articleId] ?? 0) + 1;
    _bump();
  }

  /// A search that settled with [results] articles for [terms].
  void searched({required int results, required List<String> terms}) {
    _searches++;
    if (results == 0) {
      _zeroResults++;
      _zeroTerms.addAll(terms.where((t) => t.length >= 2 && t.length <= 24).take(3));
    }
    _bump();
  }

  void _bump() {
    if (++_events >= batchSize) flush();
  }

  /// What would be sent now (also used by tests).
  Map<String, dynamic> pending() => {
    'views': Map.of(_views),
    'searches': _searches,
    'zeroResults': _zeroResults,
    'zeroTerms': _zeroTerms.take(10).toList(),
    'platform': platform,
    'language': language(),
  };

  Future<void> flush() async {
    if (_events == 0) return;
    final batch = pending();
    _views.clear();
    _zeroTerms.clear();
    _searches = _zeroResults = _events = 0;
    try {
      await send(batch);
    } catch (_) {
      // Counts are best-effort; never bother the reader.
    }
  }

  void dispose() => _lifecycle.dispose();
}

final usageReporterProvider = Provider<UsageReporter>((ref) {
  final reporter = UsageReporter(
    send: (batch) => FirebaseFunctions.instance.httpsCallable('logUsage').call<Object?>(batch),
    language: () => ref.read(contentLanguageProvider),
  );
  ref.onDispose(reporter.dispose);
  return reporter;
});
