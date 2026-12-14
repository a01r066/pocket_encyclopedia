import 'dart:math' as math;
import 'dart:ui' show Offset, Size;

/// The Equal Earth map projection (Šavrič, Patterson, Jenny 2018): every
/// country keeps its true size, and the shapes look familiar.
abstract final class EqualEarth {
  static const _a1 = 1.340264, _a2 = -0.081106, _a3 = 0.000893, _a4 = 0.003796;
  static final _m = math.sqrt(3) / 2;

  /// Projected width and height for the whole world (unit sphere).
  static const width = 2 * 2.7066297319215575;
  static const height = 2 * 1.3173627591574133;
  static const aspectRatio = width / height;

  /// Degrees → projected units, x to the right, y down; (0, 0) is the
  /// top-left corner of the map.
  static Offset project(double lat, double lng) {
    final lambda = lng * math.pi / 180;
    final theta = math.asin(_m * math.sin(lat * math.pi / 180));
    final t2 = theta * theta;
    final t6 = t2 * t2 * t2;
    final x = lambda * math.cos(theta) / (_m * (_a1 + 3 * _a2 * t2 + t6 * (7 * _a3 + 9 * _a4 * t2)));
    final y = theta * (_a1 + _a2 * t2 + t6 * (_a3 + _a4 * t2));
    return Offset(x + width / 2, height / 2 - y);
  }

  /// [project], scaled to a canvas of [size].
  static Offset toCanvas(double lat, double lng, Size size) {
    final p = project(lat, lng);
    return Offset(p.dx / width * size.width, p.dy / height * size.height);
  }
}
