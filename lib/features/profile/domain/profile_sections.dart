import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';

/// Settings pages (`/settings/<wire>`).
enum SettingsSection {
  language('language', Icons.translate),
  appearance('appearance', Icons.palette_outlined),
  reading('reading', Icons.chrome_reader_mode_outlined),
  notifications('notifications', Icons.notifications_none),
  privacy('privacy', Icons.shield_outlined);

  const SettingsSection(this.wire, this.icon);
  final String wire;
  final IconData icon;

  static SettingsSection? fromWire(String? wire) {
    final s = values.where((v) => v.wire == wire).firstOrNull;
    return s != null && visible.contains(s) ? s : null;
  }

  /// The web reader has no local notifications.
  static List<SettingsSection> get visible => [
    for (final s in values)
      if (!(kIsWeb && s == notifications)) s,
  ];

  String title(AppLocalizations l10n) => switch (this) {
    language => l10n.settingsLanguage,
    appearance => l10n.appearanceTitle,
    reading => l10n.settingsReading,
    notifications => l10n.settingsNotifications,
    privacy => l10n.settingsPrivacy,
  };
}

/// Editorial and legal pages (`/legal/<wire>`), text in
/// `assets/legal/<lang>/<wire>.md`.
enum LegalPage {
  editorialPolicy('editorial-policy', Icons.fact_check_outlined),
  sourcesPolicy('sources-policy', Icons.menu_book_outlined),
  copyright('copyright', Icons.copyright),
  privacy('privacy', Icons.privacy_tip_outlined),
  terms('terms', Icons.gavel_outlined);

  const LegalPage(this.wire, this.icon);
  final String wire;
  final IconData icon;

  static LegalPage? fromWire(String? wire) =>
      values.where((v) => v.wire == wire).firstOrNull;

  String get asset => '$wire.md';

  String title(AppLocalizations l10n) => switch (this) {
    editorialPolicy => l10n.legalEditorialPolicy,
    sourcesPolicy => l10n.legalSourcesPolicy,
    copyright => l10n.legalCopyright,
    privacy => l10n.legalPrivacy,
    terms => l10n.legalTerms,
  };
}
