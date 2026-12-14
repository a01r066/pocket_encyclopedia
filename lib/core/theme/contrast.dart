import 'dart:math' as math;
import 'dart:ui' show Color;

/// WCAG contrast ratio between two opaque colours (1 to 21).
double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// [color], darkened on light backgrounds (lightened on dark ones) just
/// enough to reach [minRatio] against [background]. Category accents stay
/// recognisable while their text stays readable in every theme.
Color readableOn(Color color, Color background, {double minRatio = 4.5}) {
  if (contrastRatio(color, background) >= minRatio) return color;
  final towards = background.computeLuminance() > 0.5 ? const Color(0xFF000000) : const Color(0xFFFFFFFF);
  for (var t = 0.05; t <= 1.0; t += 0.05) {
    final c = Color.lerp(color, towards, t)!;
    if (contrastRatio(c, background) >= minRatio) return c;
  }
  return towards;
}
