import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef BeforeSignOutHook = Future<void> Function();

/// Work that needs the user *still signed in* (rules only let the owner touch
/// their docs). AuthNotifier.logout() runs these, time-boxed, then signs out.
///
/// v1 registers none. When push notifications ship, register the hook that
/// removes this device's FCM token from `users/{uid}` here.
class BeforeSignOutHooks {
  final _hooks = <BeforeSignOutHook>[];

  void register(BeforeSignOutHook hook) => _hooks.add(hook);

  void unregister(BeforeSignOutHook hook) => _hooks.remove(hook);

  Future<void> runAll({Duration timeout = const Duration(seconds: 5)}) async {
    await Future.wait(
      _hooks.map(
        (hook) => hook().timeout(timeout).catchError((Object e) {
          // A failed hook must never block sign-out.
          debugPrint('BeforeSignOutHook failed: $e');
        }),
      ),
    );
  }
}

final beforeSignOutHooksProvider = Provider((ref) => BeforeSignOutHooks());
