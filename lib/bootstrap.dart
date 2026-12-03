
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/session_cleanup.dart';
import 'core/error/failure.dart';
import 'core/error/failure_mapper.dart';
import 'core/storage/prefs_service.dart';
import 'firebase_options_dev.dart' as dev;
import 'firebase_options_prod.dart' as prod;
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
      'Firebase is not configured for the ${F.name} flavor. Run '
      '`flutterfire configure` (see README) to generate '
      'lib/firebase_options_${F.name}.dart.',
    );
  }
  // The DEFAULT app, so every plugin's `.instance` uses this flavor's
  // project. No GoogleService-Info.plist is bundled on iOS.
  await Firebase.initializeApp(options: options);

  await FirebaseAppCheck.instance.activate(
    providerAndroid: kDebugMode
        ? const AndroidDebugProvider()
        : const AndroidPlayIntegrityProvider(),
    providerApple: kDebugMode
        ? const AppleDebugProvider()
        : const AppleAppAttestWithDeviceCheckFallbackProvider(),
  );

  final prefs = await PrefsService.create();

  final container = ProviderContainer(
    overrides: [prefsProvider.overrideWithValue(prefs)],
    retry: _retryPolicy,
  );

  final crashlytics = FirebaseCrashlytics.instance;
  await crashlytics.setCrashlyticsCollectionEnabled(F.isProd && !kDebugMode);
  FlutterError.onError = crashlytics.recordFlutterFatalError;
  PlatformDispatcher.instance.onError = (error, stack) {
    crashlytics.recordError(error, stack, fatal: true);
    return true;
  };
  unexpectedErrorReporter = (error, stack) =>
      crashlytics.recordError(error, stack, reason: 'unmapped failure');

  // Eager providers: listeners that must exist before any UI.
  container.read(sessionCleanupProvider);

  runApp(UncontrolledProviderScope(container: container, child: const App()));
}

/// Riverpod 3 retries failed providers by default. Only transient network
/// failures are worth retrying; "not found" never fixes itself.
Duration? _retryPolicy(int retryCount, Object error) {
  if (error is NetworkFailure && retryCount < 3) {
    return Duration(milliseconds: 400 * (1 << retryCount));
  }
  return null;
}
