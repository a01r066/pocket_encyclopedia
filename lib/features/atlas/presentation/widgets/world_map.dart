import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../encyclopedia/domain/entities/article.dart';
import '../../domain/equal_earth.dart';

/// The world (Equal Earth projection) with a dot per article, zoomable.
/// Dots keep their size on screen while zooming. Taps go to [onTapDots] with
/// every dot under the finger (several where places are close together).
class WorldMap extends StatefulWidget {
  const WorldMap({
    super.key,
    required this.land,
    required this.articles,
    required this.onTapDots,
    this.selectedId,
    this.semanticsLabel,
  });

  /// Rings of lng, lat pairs (assets/maps/land_110m.json).
  final List<List<double>> land;
  final List<Article> articles;
  final ValueChanged<List<Article>> onTapDots;
  final String? selectedId;
  final String? semanticsLabel;

  @override
  State<WorldMap> createState() => _WorldMapState();
}

class _WorldMapState extends State<WorldMap> {
  final _controller = TransformationController();
  double _scale = 1;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final s = _controller.value.getMaxScaleOnAxis();
      if ((s - _scale).abs() > 0.01) setState(() => _scale = s);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Screen size the view was fitted to; refitted only when it changes, so
  /// tapping dots never moves the map.
  Size? _fittedFor;

  /// On a tall screen the whole world is a thin strip, so start zoomed in
  /// until it fills most of the height, centred on the selected place (or
  /// on Africa and Europe).
  void _fit(Size viewport) {
    if (_fittedFor == viewport) return;
    _fittedFor = viewport;
    final mapW = math.min(viewport.width, viewport.height * EqualEarth.aspectRatio);
    final mapH = mapW / EqualEarth.aspectRatio;
    final ox = (viewport.width - mapW) / 2;
    final oy = (viewport.height - mapH) / 2;
    // Only when the world would be a thin strip (portrait phones).
    final s = mapH < viewport.height * 0.6 ? (viewport.height * 0.85 / mapH).clamp(1.0, 3.0) : 1.0;
    final focus = widget.articles.where((a) => a.id == widget.selectedId).firstOrNull?.place;
    final f = EqualEarth.toCanvas(focus?.lat ?? 20, focus?.lng ?? 15, Size(mapW, mapH)) + Offset(ox, oy);
    double clampAxis(double t, double view, double offset, double extent) {
      final scaledStart = s * offset;
      final scaledEnd = s * (offset + extent);
      if (scaledEnd - scaledStart <= view) return (view - (scaledStart + scaledEnd)) / 2;
      return t.clamp(view - scaledEnd, -scaledStart);
    }
    final tx = clampAxis(viewport.width / 2 - s * f.dx, viewport.width, ox, mapW);
    final ty = clampAxis(viewport.height / 2 - s * f.dy, viewport.height, oy, mapH);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _controller.value = Matrix4.translationValues(tx, ty, 0)..multiply(Matrix4.diagonal3Values(s, s, 1));
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      label: widget.semanticsLabel,
      container: true,
      child: ClipRect(
        child: LayoutBuilder(builder: (context, viewport) {
          _fit(viewport.biggest);
          return InteractiveViewer(
            transformationController: _controller,
            maxScale: 12,
            child: Center(
              child: AspectRatio(
                aspectRatio: EqualEarth.aspectRatio,
                child: LayoutBuilder(builder: (context, box) {
                  final size = box.biggest;
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapUp: (d) {
                      // About 22 logical pixels on screen, whatever the zoom.
                      final reach = 22 / _scale;
                      final hits = [
                        for (final a in widget.articles)
                          if ((EqualEarth.toCanvas(a.place!.lat, a.place!.lng, size) - d.localPosition).distance <= reach) a,
                      ];
                      if (hits.isNotEmpty) widget.onTapDots(hits);
                    },
                    child: CustomPaint(
                      size: size,
                      painter: _MapPainter(
                        land: widget.land,
                        articles: widget.articles,
                        selectedId: widget.selectedId,
                        scale: _scale,
                        // In dark mode the surface tones sit close together, so
                        // push sea and land further apart to keep the coast readable.
                        ocean: dark
                            ? Color.alphaBlend(scheme.primary.withValues(alpha: 0.06), scheme.surfaceContainerLowest)
                            : Color.alphaBlend(scheme.primary.withValues(alpha: 0.10), scheme.surface),
                        landColor: dark ? scheme.surfaceContainerHighest : scheme.surfaceContainerHigh,
                        coast: scheme.outline.withValues(alpha: dark ? 0.9 : 0.6),
                        dot: scheme.primary,
                        selected: scheme.tertiary,
                        dotEdge: scheme.surface,
                      ),
                    ),
                  );
                }),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  _MapPainter({
    required this.land,
    required this.articles,
    required this.selectedId,
    required this.scale,
    required this.ocean,
    required this.landColor,
    required this.coast,
    required this.dot,
    required this.selected,
    required this.dotEdge,
  });

  final List<List<double>> land;
  final List<Article> articles;
  final String? selectedId;
  final double scale;
  final Color ocean, landColor, coast, dot, selected, dotEdge;

  @override
  void paint(Canvas canvas, Size size) {
    // The globe's outline: the edge meridians and the poles.
    final globe = Path();
    for (var lat = -90.0; lat <= 90; lat += 5) {
      final p = EqualEarth.toCanvas(lat, -180, size);
      lat == -90 ? globe.moveTo(p.dx, p.dy) : globe.lineTo(p.dx, p.dy);
    }
    for (var lat = 90.0; lat >= -90; lat -= 5) {
      final p = EqualEarth.toCanvas(lat, 180, size);
      globe.lineTo(p.dx, p.dy);
    }
    globe.close();
    canvas.drawPath(globe, Paint()..color = ocean);

    // Rings that cross the date line are unwrapped (longitudes kept
    // continuous past ±180) and drawn twice, once on each side; the clip
    // to the globe trims the overhang. Drawing them as they are would
    // stretch a line across the whole map.
    final landPath = Path();
    void addRing(List<double> ring, double shift) {
      var prev = ring[0];
      for (var i = 0; i + 1 < ring.length; i += 2) {
        var lng = ring[i];
        while (lng - prev > 180) {
          lng -= 360;
        }
        while (prev - lng > 180) {
          lng += 360;
        }
        prev = lng;
        final p = EqualEarth.toCanvas(ring[i + 1], lng + shift, size);
        i == 0 ? landPath.moveTo(p.dx, p.dy) : landPath.lineTo(p.dx, p.dy);
      }
      landPath.close();
    }

    for (final ring in land) {
      addRing(ring, 0);
      var crosses = false;
      for (var i = 2; i + 1 < ring.length; i += 2) {
        if ((ring[i] - ring[i - 2]).abs() > 180) {
          crosses = true;
          break;
        }
      }
      if (crosses) {
        addRing(ring, 360);
        addRing(ring, -360);
      }
    }
    canvas.save();
    canvas.clipPath(globe);
    canvas.drawPath(landPath, Paint()..color = landColor);
    canvas.drawPath(
      landPath,
      Paint()
        ..color = coast
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.6 / scale,
    );
    canvas.restore();

    final r = math.max(2.0, 6 / scale);
    final edge = Paint()
      ..color = dotEdge
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5 / scale;
    Article? chosen;
    for (final a in articles) {
      if (a.id == selectedId) {
        chosen = a;
        continue;
      }
      final p = EqualEarth.toCanvas(a.place!.lat, a.place!.lng, size);
      canvas.drawCircle(p, r, Paint()..color = dot);
      canvas.drawCircle(p, r, edge);
    }
    if (chosen != null) {
      final p = EqualEarth.toCanvas(chosen.place!.lat, chosen.place!.lng, size);
      canvas.drawCircle(p, r * 1.6, Paint()..color = selected);
      canvas.drawCircle(p, r * 1.6, edge);
    }
  }

  @override
  bool shouldRepaint(_MapPainter old) =>
      old.scale != scale || old.selectedId != selectedId || !identical(old.articles, articles) || old.ocean != ocean;
}
