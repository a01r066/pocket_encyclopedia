import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/clock/clock.dart';
import '../../../../core/locale/content_language.dart';
import '../../../../core/storage/prefs_service.dart';
import '../../../../shared/providers/firebase_providers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../encyclopedia/domain/entities/article.dart';
import '../../data/history_remote_datasource.dart';
import '../../domain/history_entry.dart';

final historyRemoteProvider = Provider(
  (ref) => HistoryRemoteDataSource(ref.watch(firestoreProvider)),
);

/// The account's history (empty for guests), live from Firestore.
final accountHistoryProvider = StreamProvider<List<HistoryEntry>>((ref) {
  final uid = ref.watch(currentUserProvider.select((u) => u?.uid));
  if (uid == null) return Stream.value(const []);
  return ref.watch(historyRemoteProvider).watch(uid);
});

/// This device's history, kept in prefs so guests have one too and so it
/// works offline. When an account is signed in, every reading is also
/// written to the account, and the device's history is uploaded once after
/// sign-in.
class DeviceHistoryNotifier extends Notifier<List<HistoryEntry>> {
  static const maxEntries = 60;

  PrefsService get _prefs => ref.read(prefsProvider);
  String? _uploadedFor;

  @override
  List<HistoryEntry> build() {
    ref.listen(
      currentUserProvider.select((u) => u?.uid),
      (_, uid) => _uploadFor(uid),
      fireImmediately: true,
    );
    return _decode(ref.read(prefsProvider).historyJson);
  }

  static List<HistoryEntry> _decode(String? raw) {
    if (raw == null || raw.isEmpty) return const [];
    try {
      final list = jsonDecode(raw);
      if (list is! List) return const [];
      return [for (final item in list) ?HistoryEntry.fromJson(item)];
    } on FormatException {
      return const [];
    }
  }

  Future<void> _save() =>
      _prefs.setHistoryJson(jsonEncode([for (final e in state) e.toJson()]));

  /// Records reading [article] up to [progress] (0–1).
  Future<void> record(Article article, double progress) async {
    if (!ref.mounted) return;
    final entry = HistoryEntry(
      articleId: article.id,
      title: article.title,
      categoryId: article.categoryId,
      progress: progress.clamp(0, 1).toDouble(),
      language: ref.read(contentLanguageProvider),
      readAt: ref.read(clockProvider)(),
    );
    ref.read(_hiddenHistoryProvider.notifier).show(article.id);
    state = mergeHistory([
      [entry],
      state,
    ], limit: maxEntries);
    await _save();
    if (!ref.mounted) return;
    final uid = ref.read(currentUserProvider)?.uid;
    if (uid != null) await _push(uid, [entry]);
  }

  Future<void> remove(String articleId) async {
    // Hidden at once, before the account copy is gone (swipe to remove
    // needs the row out of the list in the same frame).
    ref.read(_hiddenHistoryProvider.notifier).hide(articleId);
    state = [
      for (final e in state)
        if (e.articleId != articleId) e,
    ];
    await _save();
    if (!ref.mounted) return;
    final uid = ref.read(currentUserProvider)?.uid;
    if (uid != null) await _quietly(() => ref.read(historyRemoteProvider).remove(uid, articleId));
  }

  /// Clears this device and, when signed in, the account's history.
  Future<void> clear() async {
    final hidden = ref.read(_hiddenHistoryProvider.notifier);
    // Not historyProvider: it depends on this notifier.
    for (final e in [...state, ...?ref.read(accountHistoryProvider).value]) {
      hidden.hide(e.articleId);
    }
    state = const [];
    await _prefs.setHistoryJson(null);
    if (!ref.mounted) return;
    final uid = ref.read(currentUserProvider)?.uid;
    if (uid != null) await _quietly(() => ref.read(historyRemoteProvider).clear(uid));
  }

  Future<void> _uploadFor(String? uid) async {
    if (uid == null || uid == _uploadedFor) return;
    _uploadedFor = uid;
    await _push(uid, state);
  }

  Future<void> _push(String uid, List<HistoryEntry> entries) async {
    if (!ref.mounted) return;
    final remote = ref.read(historyRemoteProvider);
    for (final e in entries) {
      // The rules refuse entries older than the account's copy; that is the
      // newest-wins rule doing its job, not an error.
      await _quietly(() => remote.put(uid, e));
    }
  }

  static Future<void> _quietly(Future<void> Function() run) async {
    try {
      await run();
    } catch (_) {
      // History is a convenience; never break reading over it.
    }
  }
}

final deviceHistoryProvider = NotifierProvider<DeviceHistoryNotifier, List<HistoryEntry>>(
  DeviceHistoryNotifier.new,
);

class _HiddenHistory extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};
  void hide(String id) => state = {...state, id};
  void show(String id) {
    if (state.contains(id)) state = {...state}..remove(id);
  }
}

final _hiddenHistoryProvider = NotifierProvider<_HiddenHistory, Set<String>>(_HiddenHistory.new);

/// Device and account history together: newest reading per article first.
final historyProvider = Provider<List<HistoryEntry>>((ref) {
  final device = ref.watch(deviceHistoryProvider);
  final account = ref.watch(accountHistoryProvider).value ?? const [];
  final hidden = ref.watch(_hiddenHistoryProvider);
  return [
    for (final e in mergeHistory([device, account]))
      if (!hidden.contains(e.articleId)) e,
  ];
});

/// The latest reading of one article, if any.
final historyEntryProvider = Provider.family<HistoryEntry?, String>(
  (ref, articleId) => ref.watch(
    historyProvider.select((list) => list.where((e) => e.articleId == articleId).firstOrNull),
  ),
);
