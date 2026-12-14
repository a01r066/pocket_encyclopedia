
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/session_cleanup.dart';
import 'core/error/failure.dart';
import 'core/error/failure_mapper.dart';
import 'core/storage/prefs_service.dart';
import 'firebase_options_dev.dart' as dev;
import 'firebase_options_prod.dart' as prod;
import 'features/premium/presentation/providers/premium_providers.dart';
import 'flavors.dart';
import 'shared/providers/firebase_providers.dart';

/// Init order matters: Firebase → App Check (before any Firestore call) →
/// prefs → container → crash handlers → eager providers → runApp.
///
/// No orientation lock: tablets (classrooms) need landscape and iPad
/// multitasking requires all orientations.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  final options = switch (F.appFlavor) {
    Flavor.dev => dev.DefaultFirebaseOptions.currentPlatform,
    Flavor.prod => prod.DefaultFirebaseOptions.currentPlatform,
  };
  if (options.apiKey == 'REPLACE_ME') {
    throw StateError(
      'Firebase is not configured for the ${F.name} flavor'
      '${kIsWeb ? ' on the web' : ''}. Run `flutterfire configure` (see '
      'README and docs/web-reader.md) to fill in '
      'lib/firebase_options_${F.name}.dart.',
    );
  }
  // The DEFAULT app, so every plugin's `.instance` uses this flavor's
  // project. No GoogleService-Info.plist is bundled on iOS.
  await Firebase.initializeApp(options: options);

  // The web reader uses reCAPTCHA Enterprise when a site key is given
  // (--dart-define=RECAPTCHA_SITE_KEY=…); without one it runs unattested,
  // which is fine because nothing it calls enforces App Check.
  const recaptchaKey = String.fromEnvironment('RECAPTCHA_SITE_KEY');
  if (!kIsWeb || recaptchaKey.isNotEmpty) {
    await FirebaseAppCheck.instance.activate(
      providerAndroid: kDebugMode
          ? const AndroidDebugProvider()
          : const AndroidPlayIntegrityProvider(),
      providerApple: kDebugMode
          ? const AppleDebugProvider()
          : const AppleAppAttestWithDeviceCheckFallbackProvider(),
      providerWeb: kIsWeb ? ReCaptchaEnterpriseProvider(recaptchaKey) : null,
    );
  }

  // On-device cache, so articles opened before stay readable offline and
  // reopen fast. Must be set before the first Firestore read.
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: 100 * 1024 * 1024,
  );

  final prefs = await PrefsService.create();

  final container = ProviderContainer(
    overrides: [prefsProvider.overrideWithValue(prefs)],
    retry: _retryPolicy,
  );

  // Crashlytics has no web SDK; the web keeps Flutter's default handlers.
  if (!kIsWeb) {
    final crashlytics = FirebaseCrashlytics.instance;
    await crashlytics.setCrashlyticsCollectionEnabled(F.isProd && !kDebugMode);
    FlutterError.onError = crashlytics.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      crashlytics.recordError(error, stack, fatal: true);
      return true;
    };
    unexpectedErrorReporter = (error, stack) =>
        crashlytics.recordError(error, stack, reason: 'unmapped failure');
  }
  _registerFontLicences();
  _registerMapLicence();

  // Eager providers: listeners that must exist before any UI.
  container.read(sessionCleanupProvider);
  // Handles purchases the store re-delivers at launch.
  container.read(premiumProvider);

  runApp(UncontrolledProviderScope(container: container, child: const App()));
}

/// Bundled fonts (SIL Open Font Licence) appear under About → Licences.
void _registerFontLicences() {
  LicenseRegistry.addLicense(() async* {
    for (final (family, file) in [
      ('Source Serif 4', 'SourceSerif4-OFL.txt'),
      ('Roboto', 'Roboto-OFL.txt'),
    ]) {
      final text = await rootBundle.loadString('assets/fonts/licences/$file');
      yield LicenseEntryWithLineBreaks([family], text);
    }
  });
}

/// The Map page's world outline: Natural Earth (public domain) via
/// world-atlas (ISC).
void _registerMapLicence() {
  LicenseRegistry.addLicense(() async* {
    final text = await rootBundle.loadString('assets/maps/world-atlas-LICENSE.txt');
    yield LicenseEntryWithLineBreaks(
      ['world-atlas (Natural Earth map data)'],
      'Map outline: Natural Earth, public domain (naturalearthdata.com).\n\n$text',
    );
  });
}

/// Riverpod 3 retries failed providers by default. Only transient network
/// failures are worth retrying; "not found" never fixes itself.
Duration? _retryPolicy(int retryCount, Object error) {
  if (error is NetworkFailure && retryCount < 3) {
    return Duration(milliseconds: 400 * (1 << retryCount));
  }
  return null;
}
