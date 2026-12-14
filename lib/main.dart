import 'package:flutter/services.dart';

import 'bootstrap.dart';
import 'flavors.dart';

/// Run with `flutter run --flavor dev` or `--flavor prod`. The web has no
/// flavors: build it with `--dart-define=FLAVOR=prod` (default dev).
Future<void> main() async {
  const webFlavor = String.fromEnvironment('FLAVOR', defaultValue: 'dev');
  F.appFlavor = Flavor.values.firstWhere(
    (f) => f.name == (appFlavor ?? webFlavor),
    orElse: () => Flavor.dev,
  );
  await bootstrap();
}
