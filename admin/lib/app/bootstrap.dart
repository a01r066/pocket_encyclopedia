import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:material_ui/material_ui.dart';

import '../core/firebase/emulator_options.dart';
import '../core/firebase/firebase_options_dev.dart' as dev;
import '../core/firebase/firebase_options_prod.dart' as prod;
import 'app.dart';
import 'env.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();
  final env = AdminEnv.current;
  await Firebase.initializeApp(
    options: switch (env) {
      AdminEnv.dev => dev.DefaultFirebaseOptions.currentPlatform,
      AdminEnv.prod => prod.DefaultFirebaseOptions.currentPlatform,
      AdminEnv.emulator => emulatorOptions,
    },
  );
  if (env == AdminEnv.emulator) {
    await FirebaseAuth.instance.useAuthEmulator('localhost', 9099);
    FirebaseFirestore.instance.useFirestoreEmulator('localhost', 8080);
    await FirebaseStorage.instance.useStorageEmulator('localhost', 9199);
    FirebaseFunctions.instance.useFunctionsEmulator('localhost', 5001);
  }
  runApp(const ProviderScope(child: AdminApp()));
}
