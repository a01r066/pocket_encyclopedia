import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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

/// The language articles, categories and quizzes are shown in. Follows the
/// device language (like the UI strings) and updates when it changes.
final contentLanguageProvider =
    NotifierProvider<ContentLanguageNotifier, String>(
      ContentLanguageNotifier.new,
    );

class ContentLanguageNotifier extends Notifier<String>
    with WidgetsBindingObserver {
  @override
  String build() {
    final binding = WidgetsBinding.instance;
    binding.addObserver(this);
    ref.onDispose(() => binding.removeObserver(this));
    return contentLanguageFor(binding.platformDispatcher.locales);
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    state = contentLanguageFor(
      locales ?? WidgetsBinding.instance.platformDispatcher.locales,
    );
  }
}
