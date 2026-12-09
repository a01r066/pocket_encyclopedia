import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

extension CacheFor on Ref {
  /// Keeps an autoDispose provider's value for [duration] after its last
  /// listener leaves, so returning to a screen is instant. Call after the
  /// value has loaded, so failures aren't cached.
  void cacheFor(Duration duration) {
    final link = keepAlive();
    Timer? timer;
    onCancel(() => timer = Timer(duration, link.close));
    onResume(() => timer?.cancel());
    onDispose(() => timer?.cancel());
  }
}
