import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'localized_text.dart';

/// Which language titles show in in lists and on the dashboard (the EN/VI
/// switch in the sidebar). Editors always show both languages side by side.
final displayLanguageProvider = NotifierProvider<DisplayLanguage, String>(DisplayLanguage.new);

class DisplayLanguage extends Notifier<String> {
  @override
  String build() => 'en';

  void set(String lang) => state = lang;
}

extension DisplayText on LocalizedText {
  /// [lang] when translated, otherwise English.
  String shown(String lang) => lang == 'vi' && viValue.isNotEmpty ? vi : en;
}
