/// Which Firebase project the portal talks to, chosen at build time:
///   flutter run -d chrome --dart-define=FLAVOR=dev
///   flutter build web --dart-define=FLAVOR=prod
///   flutter run -d chrome --dart-define=USE_EMULATORS=true   (local emulators)
enum AdminEnv {
  dev('DEV'),
  prod('PRODUCTION'),
  emulator('EMULATOR');

  const AdminEnv(this.badge);
  final String badge;

  static const _flavor = String.fromEnvironment('FLAVOR', defaultValue: 'dev');
  static const _emulators = bool.fromEnvironment('USE_EMULATORS');

  static AdminEnv get current => _emulators
      ? AdminEnv.emulator
      : _flavor == 'prod'
          ? AdminEnv.prod
          : AdminEnv.dev;
}
