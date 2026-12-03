enum Flavor { dev, prod }

/// Flavor accessor. `main.dart` sets [appFlavor] from Flutter's `appFlavor`
/// (the value passed with `--flavor`).
class F {
  static Flavor appFlavor = Flavor.dev;

  static String get name => appFlavor.name;

  static String get title => switch (appFlavor) {
        Flavor.dev => 'Pocket Encyclopedia Dev',
        Flavor.prod => 'Pocket Encyclopedia',
      };

  static bool get isDev => appFlavor == Flavor.dev;
  static bool get isProd => appFlavor == Flavor.prod;
}
