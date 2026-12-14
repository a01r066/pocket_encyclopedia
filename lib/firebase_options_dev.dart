// PLACEHOLDER — replace by running, against your *dev* Firebase project:
//
//   flutterfire configure --project=<dev-project-id> \
//     --out=lib/firebase_options_dev.dart \
//     --ios-bundle-id=com.pocketencyclopedia.app.dev \
//     --android-package-name=com.pocketencyclopedia.app.dev \
//     --platforms=android,ios,web
//
// bootstrap.dart refuses to start while these placeholder values are present.
// ignore_for_file: lines_longer_than_80_chars
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError('Only Android and iOS are configured.');
    }
  }

  /// The project's web app (shared with the admin portal). Public values.
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAAoWz803J3sWs_Wy-jOsnpw_kTYyAD4Yg',
    appId: '1:754999400034:web:6e588d23cc195f92ad233b',
    messagingSenderId: '754999400034',
    projectId: 'pocketencyclopedia-dev',
    authDomain: 'pocketencyclopedia-dev.firebaseapp.com',
    storageBucket: 'pocketencyclopedia-dev.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyB7S2hHcfXqpch3X6jbTaMVDeGDSed06Ok',
    appId: '1:754999400034:android:ce3d61ad62c39a4dad233b',
    messagingSenderId: '754999400034',
    projectId: 'pocketencyclopedia-dev',
    storageBucket: 'pocketencyclopedia-dev.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAuXtQiSi8ugYJ5VMOqphRkTw0L8z3-ptg',
    appId: '1:754999400034:ios:8f772c3ed5d2900cad233b',
    messagingSenderId: '754999400034',
    projectId: 'pocketencyclopedia-dev',
    storageBucket: 'pocketencyclopedia-dev.firebasestorage.app',
    iosClientId: '754999400034-k640fo1tt0mes7ltriv2pjj3951b3pnv.apps.googleusercontent.com',
    iosBundleId: 'com.pocketencyclopedia.app.dev',
  );
}
