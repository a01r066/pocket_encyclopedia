import 'dart:ui' show TextRange;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../../core/speech/speech_service.dart';
import '../../../../core/storage/prefs_service.dart';
import '../../../../shared/providers/firebase_providers.dart';
import '../../../profiles/presentation/providers/profiles_providers.dart';
import '../../domain/entities/article.dart';
import '../../domain/entities/reading_level.dart';

// Reading level ---------------------------------------------------------------

/// Sets the active reader's level (see profilesProvider).
class ReadingLevelNotifier extends StateNotifier<ReadingLevel> {
  ReadingLevelNotifier(this._profiles, super.level);

  final ProfilesNotifier _profiles;

  Future<void> set(ReadingLevel level) async {
    state = level;
    await _profiles.setLevel(level);
  }
}

/// The active reader's level; applies to every article.
final readingLevelProvider =
    StateNotifierProvider<ReadingLevelNotifier, ReadingLevel>(
  (ref) => ReadingLevelNotifier(
    ref.read(profilesProvider.notifier),
    ref.watch(activeProfileProvider.select((p) => p.level)),
  ),
);

// Read aloud ------------------------------------------------------------------

/// What read-aloud is doing: which part and word is being spoken.
@immutable
class ReadAloudState {
  const ReadAloudState({this.speaking = false, this.partId, this.start = 0, this.end = 0});

  static const idle = ReadAloudState();

  final bool speaking;

  /// The part being read (see [speechPartsFor]), or null.
  final String? partId;

  /// The word being spoken in that part; empty until the engine reports one.
  final int start;
  final int end;

  /// The highlighted range in [part], or null when nothing in it is spoken.
  TextRange? highlightIn(String part) =>
      speaking && partId == part && end > start ? TextRange(start: start, end: end) : null;

  @override
  bool operator ==(Object other) =>
      other is ReadAloudState &&
      other.speaking == speaking &&
      other.partId == partId &&
      other.start == start &&
      other.end == end;

  @override
  int get hashCode => Object.hash(speaking, partId, start, end);
}

/// Page-scoped: disposing stops speech, so leaving the article always
/// silences it.
class ReadAloudNotifier extends StateNotifier<ReadAloudState> {
  ReadAloudNotifier(this._speech) : super(ReadAloudState.idle);

  final SpeechService _speech;
  int _run = 0;

  /// Reads [parts] from [fromPartId] (or from the top) in [language],
  /// stopping anything already playing first.
  Future<void> play(List<SpeechPart> parts, {String language = 'en', String? fromPartId}) async {
    if (state.speaking) await _speech.stop();
    final run = ++_run;
    final from = fromPartId == null ? 0 : parts.indexWhere((p) => p.id == fromPartId);
    final queue = parts.sublist(from < 0 ? 0 : from);
    if (queue.isEmpty) return;
    state = ReadAloudState(speaking: true, partId: queue.first.id);
    try {
      await _speech.speakAll(
        queue,
        language: language,
        onProgress: (p) {
          if (mounted && run == _run) {
            state = ReadAloudState(speaking: true, partId: p.partId, start: p.start, end: p.end);
          }
        },
      );
    } finally {
      if (mounted && run == _run) state = ReadAloudState.idle;
    }
  }

  /// App-bar button: start from the top, or stop.
  Future<void> toggle(List<SpeechPart> parts, {String language = 'en'}) =>
      state.speaking ? stop() : play(parts, language: language);

  Future<void> stop() async {
    _run++;
    await _speech.stop();
    if (mounted) state = ReadAloudState.idle;
  }

  @override
  void dispose() {
    _run++;
    _speech.stop();
    super.dispose();
  }
}

final readAloudProvider = StateNotifierProvider.autoDispose
    .family<ReadAloudNotifier, ReadAloudState, String>(
  (ref, articleId) => ReadAloudNotifier(ref.watch(speechServiceProvider)),
);

/// Part ids for highlighting: the title, the summary, then each section's
/// heading and body.
abstract final class SpeechParts {
  static const title = 'title';
  static const summary = 'summary';
  static String heading(int i) => 's$i.heading';
  static String body(int i) => 's$i.body';
}

/// What read-aloud says for [article] at [level].
List<SpeechPart> speechPartsFor(Article article, ReadingLevel level) => [
      SpeechPart(SpeechParts.title, article.title),
      SpeechPart(SpeechParts.summary, article.summaryFor(level)),
      for (final (i, s) in article.sections.indexed) ...[
        SpeechPart(SpeechParts.heading(i), s.heading),
        SpeechPart(SpeechParts.body(i), s.bodyFor(level)),
      ],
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
