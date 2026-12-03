import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Read-aloud abstraction so widgets and tests don't depend on the plugin.
abstract interface class SpeechService {
  /// Speaks [parts] in order. Completes when finished or stopped.
  Future<void> speakAll(List<String> parts);

  Future<void> stop();
}

/// Uses the device's own text-to-speech engine: offline, no account.
class FlutterTtsSpeechService implements SpeechService {
  FlutterTtsSpeechService() : _tts = FlutterTts();

  final FlutterTts _tts;
  bool _configured = false;
  int _run = 0;

  /// Android limits one utterance to ~4000 characters; stay well under.
  static const _maxChunk = 1500;

  Future<void> _configure() async {
    if (_configured) return;
    await _tts.awaitSpeakCompletion(true);
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.45); // a calm pace for young listeners
    _configured = true;
  }

  @override
  Future<void> speakAll(List<String> parts) async {
    await _configure();
    final run = ++_run;
    for (final part in parts.expand(_chunk)) {
      if (run != _run) return; // stopped or restarted
      await _tts.speak(part);
    }
  }

  @override
  Future<void> stop() async {
    _run++;
    await _tts.stop();
  }

  static Iterable<String> _chunk(String text) sync* {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    if (trimmed.length <= _maxChunk) {
      yield trimmed;
      return;
    }
    final buffer = StringBuffer();
    for (final sentence in trimmed.split(RegExp(r'(?<=[.!?])\s+'))) {
      if (buffer.length + sentence.length > _maxChunk && buffer.isNotEmpty) {
        yield buffer.toString();
        buffer.clear();
      }
      buffer.write(buffer.isEmpty ? sentence : ' $sentence');
    }
    if (buffer.isNotEmpty) yield buffer.toString();
  }
}

final speechServiceProvider =
    Provider<SpeechService>((ref) => FlutterTtsSpeechService());
