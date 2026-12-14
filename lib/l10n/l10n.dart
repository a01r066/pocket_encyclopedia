import 'package:material_ui/material_ui.dart';

import 'gen/app_localizations.dart';

export 'gen/app_localizations.dart';

/// Localization delegates for the app. The generated
/// `AppLocalizations.localizationsDelegates` brings `flutter_localizations`'
/// Material strings, which the `material_ui` widgets do not read; these are
/// `material_ui`'s own, so Material widgets work in Vietnamese too.
const appLocalizationsDelegates = <LocalizationsDelegate<dynamic>>[
  AppLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
];

extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
