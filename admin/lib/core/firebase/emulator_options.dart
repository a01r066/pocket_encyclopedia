import 'package:firebase_core/firebase_core.dart';

/// Options for the local emulators (`firebase emulators:start`). The `demo-`
/// prefix keeps the emulators from ever reaching a real project.
const emulatorOptions = FirebaseOptions(
  apiKey: 'demo-api-key',
  appId: '1:1:web:1',
  messagingSenderId: '1',
  projectId: 'demo-encyclopedia',
  storageBucket: 'demo-encyclopedia.appspot.com',
  authDomain: 'localhost',
);
