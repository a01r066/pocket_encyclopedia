import 'dart:math';
import 'dart:ui' show Offset;

import 'package:flutter/foundation.dart';

import '../../encyclopedia/domain/entities/article.dart';

/// "Find it": the picture's labels are hidden and the reader taps where each
/// one is. Positions are fractions of the picture (0–1, as labels store
/// them).
@immutable
class FindItGame {
  const FindItGame._({
    required this.targets,
    this.index = 0,
    this.missesNow = 0,
    this.firstTry = 0,
    this.lastMiss,
  });

  factory FindItGame.start(List<ImageLabel> labels, {Random? random, int maxRounds = 5}) {
    final shuffled = [...labels]..shuffle(random ?? Random());
    return FindItGame._(targets: shuffled.take(maxRounds).toList());
  }

  /// A tap this close to the label (as a fraction of the picture's width)
  /// counts.
  static const radius = 0.12;

  /// Misses before the spot is shown.
  static const hintAfter = 2;

  final List<ImageLabel> targets;
  final int index;
  final int missesNow;

  /// Labels found without a miss.
  final int firstTry;

  /// Where the last wrong tap was, to mark it.
  final Offset? lastMiss;

  bool get done => index >= targets.length;
  ImageLabel? get current => done ? null : targets[index];
  bool get showHint => missesNow >= hintAfter;

  /// The game after a tap at [at]; [aspect] is width / height of the picture,
  /// so distance is measured in the same units across and down.
  FindItGame tap(Offset at, {double aspect = 4 / 3}) {
    final target = current;
    if (target == null) return this;
    final dx = at.dx - target.x;
    final dy = (at.dy - target.y) / aspect;
    final hit = sqrt(dx * dx + dy * dy) <= radius;
    if (!hit) {
      return FindItGame._(
        targets: targets,
        index: index,
        missesNow: missesNow + 1,
        firstTry: firstTry,
        lastMiss: at,
      );
    }
    return FindItGame._(
      targets: targets,
      index: index + 1,
      firstTry: firstTry + (missesNow == 0 ? 1 : 0),
    );
  }
}
