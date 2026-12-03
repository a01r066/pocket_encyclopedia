// PLACEHOLDER — replace by running, against your *prod* Firebase project:
//
//   flutterfire configure --project=<prod-project-id> \
//     --out=lib/firebase_options_prod.dart \
//     --ios-bundle-id=com.pocketencyclopedia.app \
//     --android-package-name=com.pocketencyclopedia.app \
//     --platforms=android,ios
//
// bootstrap.dart refuses to start while these placeholder values are present.
// ignore_for_file: lines_longer_than_80_chars
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError('Only Android and iOS are configured.');
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDECSjOb0UORLe3H_73iRdrfVQnuz541og',
    appId: '1:76223949451:android:89a77d7cfb88f1287b828e',
    messagingSenderId: '76223949451',
    projectId: 'pocketencyclopedia-b7757',
    storageBucket: 'pocketencyclopedia-b7757.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBvqMwxpkyW6uy4SBSWuStFOTCTIbnVOUs',
    appId: '1:76223949451:ios:a35361fae3390e777b828e',
    messagingSenderId: '76223949451',
    projectId: 'pocketencyclopedia-b7757',
    storageBucket: 'pocketencyclopedia-b7757.firebasestorage.app',
    iosClientId: '76223949451-m81kmk4gf7tkgdkn15fi20g8riudcp33.apps.googleusercontent.com',
    iosBundleId: 'com.pocketencyclopedia.app',
  );
}
