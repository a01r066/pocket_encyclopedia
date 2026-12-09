import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// One piece of text to read, with an id the UI uses to highlight it.
@immutable
class SpeechPart {
  const SpeechPart(this.id, this.text);
  final String id;
  final String text;
}

/// The word being spoken: [start]..[end] are offsets into that part's text.
typedef SpeechProgress = ({String partId, int start, int end});

/// Read-aloud abstraction so widgets and tests don't depend on the plugin.
abstract interface class SpeechService {
  /// Speaks [parts] in order in [language] ('en', 'vi'). [onProgress]
  /// reports each word as it's spoken, when the engine supports it.
  /// Completes when finished or stopped.
  Future<void> speakAll(
    List<SpeechPart> parts, {
    String language = 'en',
    ValueChanged<SpeechProgress>? onProgress,
  });

  Future<void> stop();
}

/// Uses the device's own text-to-speech engine: offline, no account.
class FlutterTtsSpeechService implements SpeechService {
  FlutterTtsSpeechService() : _tts = FlutterTts();

  final FlutterTts _tts;
  bool _configured = false;
  String? _language;
  int _run = 0;

  /// The chunk being spoken, to map engine offsets back to the part.
  ({String partId, int offset})? _current;
  ValueChanged<SpeechProgress>? _onProgress;

  static const _voices = {'en': 'en-US', 'vi': 'vi-VN'};

  Future<void> _configure(String language) async {
    if (!_configured) {
      await _tts.awaitSpeakCompletion(true);
      await _tts.setSpeechRate(0.45); // a calm pace for young listeners
      _tts.setProgressHandler((text, start, end, word) {
        final current = _current;
        if (current == null) return;
        _onProgress?.call((
          partId: current.partId,
          start: current.offset + start,
          end: current.offset + end,
        ));
      });
      _configured = true;
    }
    if (_language == language) return;
    final voice = _voices[language] ?? 'en-US';
    // Fall back to the engine's default voice if this one isn't installed.
    final available = await _tts.isLanguageAvailable(voice);
    if (available == true) await _tts.setLanguage(voice);
    _language = language;
  }

  @override
  Future<void> speakAll(
    List<SpeechPart> parts, {
    String language = 'en',
    ValueChanged<SpeechProgress>? onProgress,
  }) async {
    final run = ++_run;
    await _configure(language);
    _onProgress = onProgress;
    try {
      for (final part in parts) {
        for (final (text, offset) in chunks(part.text)) {
          if (run != _run) return; // stopped or restarted
          _current = (partId: part.id, offset: offset);
          await _tts.speak(text);
        }
      }
    } finally {
      if (run == _run) {
        _current = null;
        _onProgress = null;
      }
    }
  }

  @override
  Future<void> stop() async {
    _run++;
    _current = null;
    _onProgress = null;
    await _tts.stop();
  }

  /// Android limits one utterance to ~4000 characters; stay well under.
  static const maxChunk = 1500;

  /// Splits [text] at sentence ends into chunks of at most [maxChunk]
  /// characters, with each chunk's offset in [text] so word positions map
  /// back exactly.
  @visibleForTesting
  static Iterable<(String, int)> chunks(String text) sync* {
    if (text.trim().isEmpty) return;
    if (text.length <= maxChunk) {
      yield (text, 0);
      return;
    }
    final ends = [
      for (final m in RegExp(r'[.!?]\s+').allMatches(text)) m.end,
      text.length,
    ];
    var start = 0;
    var last = 0;
    for (final end in ends) {
      if (end - start > maxChunk && last > start) {
        yield (text.substring(start, last), start);
        start = last;
      }
      last = end;
    }
    if (start < text.length) yield (text.substring(start), start);
  }
}

final speechServiceProvider = Provider<SpeechService>(
  (ref) => FlutterTtsSpeechService(),
);
