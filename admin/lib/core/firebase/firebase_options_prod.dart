// Placeholder. `tool/admin_setup.sh` replaces this file with the web app's
// config for pocketencyclopedia-b7757 (flutterfire configure --platforms=web).
import 'package:firebase_core/firebase_core.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform => throw UnsupportedError(
        'No Firebase web config for prod yet. Run ./tool/admin_setup.sh, or '
        'use --dart-define=USE_EMULATORS=true.',
      );
}
