import 'package:flutter_riverpod/legacy.dart';

import '../../../../core/speech/speech_service.dart';
import '../../../../core/storage/prefs_service.dart';
import '../../../../shared/providers/firebase_providers.dart';
import '../../domain/entities/article.dart';
import '../../domain/entities/reading_level.dart';

// Reading level ---------------------------------------------------------------

class ReadingLevelNotifier extends StateNotifier<ReadingLevel> {
  ReadingLevelNotifier(this._prefs)
      : super(ReadingLevel.fromWire(_prefs.readingLevel));

  final PrefsService _prefs;

  Future<void> set(ReadingLevel level) async {
    state = level;
    await _prefs.setReadingLevel(level.wire);
  }
}

/// Device-wide choice; applies to every article.
final readingLevelProvider =
    StateNotifierProvider<ReadingLevelNotifier, ReadingLevel>(
  (ref) => ReadingLevelNotifier(ref.watch(prefsProvider)),
);

// Read aloud ------------------------------------------------------------------

/// `true` while speaking. Page-scoped: disposing stops speech, so leaving
/// the article always silences it.
class ReadAloudNotifier extends StateNotifier<bool> {
  ReadAloudNotifier(this._speech) : super(false);

  final SpeechService _speech;

  Future<void> toggle(List<String> parts) async {
    if (state) {
      await stop();
      return;
    }
    state = true;
    try {
      await _speech.speakAll(parts);
    } finally {
      if (mounted) state = false;
    }
  }

  Future<void> stop() async {
    await _speech.stop();
    if (mounted) state = false;
  }

  @override
  void dispose() {
    _speech.stop();
    super.dispose();
  }
}

final readAloudProvider =
    StateNotifierProvider.autoDispose.family<ReadAloudNotifier, bool, String>(
  (ref, articleId) => ReadAloudNotifier(ref.watch(speechServiceProvider)),
);

/// What read-aloud says for [article] at [level].
List<String> speechPartsFor(Article article, ReadingLevel level) => [
      article.title,
      article.summaryFor(level),
      for (final s in article.sections) ...[s.heading, s.bodyFor(level)],
    ];

// Last read -------------------------------------------------------------------

typedef LastRead = ({String id, String title, String categoryId});

class LastReadNotifier extends StateNotifier<LastRead?> {
  LastReadNotifier(this._prefs) : super(_read(_prefs));

  final PrefsService _prefs;

  static LastRead? _read(PrefsService prefs) {
    final m = prefs.lastRead;
    final id = m['id'], title = m['title'], categoryId = m['categoryId'];
    if (id == null || title == null || categoryId == null) return null;
    return (id: id, title: title, categoryId: categoryId);
  }

  Future<void> record(Article article) async {
    if (state?.id == article.id) return;
    state = (id: article.id, title: article.title, categoryId: article.categoryId);
    await _prefs.setLastRead({
      'id': article.id,
      'title': article.title,
      'categoryId': article.categoryId,
    });
  }
}

/// The last article opened on this device (feeds "Continue reading").
final lastReadProvider = StateNotifierProvider<LastReadNotifier, LastRead?>(
  (ref) => LastReadNotifier(ref.watch(prefsProvider)),
);
