import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/prefs_service.dart';
import '../../shared/providers/firebase_providers.dart';

/// Content languages the app can show. English is always present in the
/// data; other languages fall back to it string by string.
const contentLanguages = {'en', 'vi'};

/// Picks the first of [locales] the app has content for, else English.
/// Mirrors how MaterialApp resolves the UI language from the same list.
String contentLanguageFor(List<Locale> locales) {
  for (final l in locales) {
    if (contentLanguages.contains(l.languageCode)) return l.languageCode;
  }
  return 'en';
}

/// On the web, `?lang=vi` (or `en`) in the link the reader opened: search
/// results and shared article links use it, and it picks the language for
/// this visit. Null elsewhere or without a valid value.
String? linkLanguage([Uri? link]) {
  if (link == null && !kIsWeb) return null;
  final value = (link ?? Uri.base).queryParameters['lang'];
  return contentLanguages.contains(value) ? value : null;
}

/// The language chosen in Settings → Language, or null to follow the
/// device. Drives both the app's words and the content language.
final appLanguageProvider = NotifierProvider<AppLanguageNotifier, String?>(
  AppLanguageNotifier.new,
);

class AppLanguageNotifier extends Notifier<String?> {
  PrefsService get _prefs => ref.read(prefsProvider);

  @override
  String? build() {
    final fromLink = linkLanguage();
    if (fromLink != null) return fromLink;
    final String? saved;
    try {
      saved = ref.watch(prefsProvider).uiLanguage;
    } catch (_) {
      // No prefs (some widget tests): follow the device.
      return null;
    }
    return contentLanguages.contains(saved) ? saved : null;
  }

  Future<void> set(String? code) async {
    final value = contentLanguages.contains(code) ? code : null;
    state = value;
    await _prefs.setUiLanguage(value);
  }
}

/// The language articles, categories and quizzes are shown in: the one
/// chosen in Settings, else the device language (updates when it changes).
final contentLanguageProvider =
    NotifierProvider<ContentLanguageNotifier, String>(
      ContentLanguageNotifier.new,
    );

class ContentLanguageNotifier extends Notifier<String>
    with WidgetsBindingObserver {
  @override
  String build() {
    final chosen = ref.watch(appLanguageProvider);
    final binding = WidgetsBinding.instance;
    binding.addObserver(this);
    ref.onDispose(() => binding.removeObserver(this));
    return chosen ?? contentLanguageFor(binding.platformDispatcher.locales);
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    if (ref.read(appLanguageProvider) != null) return;
    state = contentLanguageFor(
      locales ?? WidgetsBinding.instance.platformDispatcher.locales,
    );
  }
}
