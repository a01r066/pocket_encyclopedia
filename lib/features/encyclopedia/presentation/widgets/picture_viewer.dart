import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../field_guides/data/guide_images.dart';
import '../../domain/entities/article.dart';
import 'category_visuals.dart';
import 'labelled_illustration.dart';

/// Opens [illustration] full screen: pinch or double-tap to zoom, labels
/// that stay tappable, and a caption.
Future<void> showPictureViewer(
  BuildContext context, {
  required Illustration illustration,
  required CategoryVisual visual,
  Object? heroTag,
  bool saved = false,
}) => Navigator.of(context).push(
  PageRouteBuilder<void>(
    opaque: false,
    barrierColor: Colors.black,
    transitionDuration: const Duration(milliseconds: 250),
    reverseTransitionDuration: const Duration(milliseconds: 200),
    pageBuilder: (_, _, _) => PictureViewer(
      illustration: illustration,
      visual: visual,
      heroTag: heroTag,
      saved: saved,
    ),
    transitionsBuilder: (_, animation, _, child) =>
        FadeTransition(opacity: animation, child: child),
  ),
);

class PictureViewer extends StatefulWidget {
  const PictureViewer({
    super.key,
    required this.illustration,
    required this.visual,
    this.heroTag,
    this.saved = false,
  });

  final Illustration illustration;

  /// The picture belongs to a downloaded field guide (separate cache).
  final bool saved;
  final CategoryVisual visual;
  final Object? heroTag;

  @override
  State<PictureViewer> createState() => _PictureViewerState();
}

class _PictureViewerState extends State<PictureViewer> {
  final _transform = TransformationController();
  bool _showLabels = true;
  bool _zoomed = false;
  double _drag = 0;
  Offset? _doubleTapAt;
  final _childKey = GlobalKey();

  static const _maxScale = 4.0;
  static const _doubleTapScale = 2.5;

  @override
  void initState() {
    super.initState();
    _transform.addListener(() {
      final zoomed = _transform.value.getMaxScaleOnAxis() > 1.01;
      if (zoomed != _zoomed) setState(() => _zoomed = zoomed);
    });
  }

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  void _toggleZoom() {
    if (_zoomed) {
      _transform.value = Matrix4.identity();
      return;
    }
    // Zoom towards the tapped point, in the viewer's (unzoomed) coordinates.
    final box = _childKey.currentContext?.findRenderObject() as RenderBox?;
    final at = _doubleTapAt;
    final p = box == null || at == null ? Offset.zero : box.globalToLocal(at);
    _transform.value = Matrix4.identity()
      ..translateByDouble(
        -p.dx * (_doubleTapScale - 1),
        -p.dy * (_doubleTapScale - 1),
        0,
        1,
      )
      ..scaleByDouble(_doubleTapScale, _doubleTapScale, 1, 1);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ill = widget.illustration;
    final labels = ill.labels;
    final caption = [
      if (ill.altText.isNotEmpty) ill.altText,
      if (ill.credit case final c? when c.isNotEmpty) l10n.imageCredit(c),
    ].join('\n');

    Widget picture = AspectRatio(
      aspectRatio: 4 / 3,
      child: LayoutBuilder(
        builder: (context, box) => Stack(
          fit: StackFit.expand,
          children: [
            // Double-tap is detected on the picture only, so a tap on a label
            // opens it straight away instead of waiting out the double-tap.
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onDoubleTapDown: (d) => _doubleTapAt = d.globalPosition,
              onDoubleTap: _toggleZoom,
              child: Semantics(
                image: true,
                label: ill.altText,
                child: CachedNetworkImage(
                  imageUrl: ill.imageUrl!,
                  cacheManager: widget.saved ? fieldGuideImageCache : null,
                  fit: BoxFit.contain,
                  // Full resolution here, for zooming in.
                  errorWidget: (_, _, _) => Icon(
                    widget.visual.icon,
                    size: 64,
                    color: widget.visual.color,
                  ),
                ),
              ),
            ),
            if (_showLabels)
              for (final label in labels)
                Positioned(
                  left: label.x * box.maxWidth - LabelHotspot.size / 2,
                  top: label.y * box.maxHeight - LabelHotspot.size / 2,
                  child: LabelHotspot(
                    label: label,
                    color: widget.visual.color,
                    onTap: () => showLabelSheet(context, label),
                  ),
                ),
          ],
        ),
      ),
    );
    if (widget.heroTag != null) {
      picture = Hero(tag: widget.heroTag!, child: picture);
    }

    return Theme(
      data: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: widget.visual.color,
          brightness: Brightness.dark,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: GestureDetector(
          // Swipe down to close, but only when not zoomed (then drags pan).
          onVerticalDragUpdate: _zoomed
              ? null
              : (d) => setState(() => _drag += d.delta.dy),
          onVerticalDragEnd: _zoomed
              ? null
              : (d) {
                  if (_drag > 120 || (d.primaryVelocity ?? 0) > 900) {
                    Navigator.of(context).maybePop();
                  } else {
                    setState(() => _drag = 0);
                  }
                },
          child: Stack(
            children: [
              Positioned.fill(
                child: Transform.translate(
                  offset: Offset(0, _drag.clamp(0, double.infinity)),
                  child: InteractiveViewer(
                    transformationController: _transform,
                    minScale: 1,
                    maxScale: _maxScale,
                    panEnabled: _zoomed,
                    child: Center(key: _childKey, child: picture),
                  ),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    children: [
                      IconButton.filledTonal(
                        tooltip: l10n.pictureViewerClose,
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                      const Spacer(),
                      if (labels.isNotEmpty)
                        IconButton.filledTonal(
                          tooltip: _showLabels
                              ? l10n.pictureViewerHideLabels
                              : l10n.pictureViewerShowLabels,
                          isSelected: _showLabels,
                          icon: const Icon(Icons.label_off_outlined),
                          selectedIcon: const Icon(Icons.label_outline),
                          onPressed: () =>
                              setState(() => _showLabels = !_showLabels),
                        ),
                    ],
                  ),
                ),
              ),
              if (caption.isNotEmpty)
                Align(
                  alignment: Alignment.bottomCenter,
                  child: SafeArea(
                    child: Container(
                      width: double.infinity,
                      margin: const EdgeInsets.all(12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        caption,
                        style: const TextStyle(
                          color: Colors.white,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
