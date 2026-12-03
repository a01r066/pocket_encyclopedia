import 'package:flutter/services.dart';

import 'bootstrap.dart';
import 'flavors.dart';

/// Run with `flutter run --flavor dev` or `--flavor prod`.
Future<void> main() async {
  F.appFlavor = Flavor.values.firstWhere(
    (f) => f.name == appFlavor,
    orElse: () => Flavor.dev,
  );
  await bootstrap();
}
