import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../domain/entities/article.dart';
import 'category_visuals.dart';

/// The article's main picture with tappable label hotspots
/// ("explore by image"). Without an image URL it draws a placeholder in the
/// category colour, so labels and layout can be reviewed before art exists.
class LabelledIllustration extends StatelessWidget {
  const LabelledIllustration({
    super.key,
    required this.illustration,
    required this.visual,
  });

  final Illustration illustration;
  final CategoryVisual visual;

  static const _aspectRatio = 4 / 3;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final labels = illustration.labels;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: AspectRatio(
            aspectRatio: _aspectRatio,
            child: LayoutBuilder(
              builder: (context, box) => Stack(
                fit: StackFit.expand,
                children: [
                  Semantics(
                    container: true,
                    image: true,
                    label: illustration.altText,
                    child: _image(context),
                  ),
                  for (final label in labels)
                    Positioned(
                      left: label.x * box.maxWidth - _Hotspot.size / 2,
                      top: label.y * box.maxHeight - _Hotspot.size / 2,
                      child: _Hotspot(
                        label: label,
                        color: visual.color,
                        onTap: () => _showLabel(context, label),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (labels.isNotEmpty)
          Text(
            l10n.articleExploreImage,
            style: theme.textTheme.labelMedium
                ?.copyWith(color: theme.colorScheme.primary),
          ),
        if (illustration.credit case final credit? when credit.isNotEmpty)
          Text(
            l10n.imageCredit(credit),
            style: theme.textTheme.labelSmall
                ?.copyWith(color: theme.colorScheme.outline),
          ),
      ],
    );
  }

  Widget _image(BuildContext context) {
    final url = illustration.imageUrl;
    if (url == null || url.isEmpty) return _Placeholder(visual: visual);
    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      placeholder: (_, _) => _Placeholder(visual: visual, showCaption: false),
      errorWidget: (_, _, _) => _Placeholder(visual: visual),
    );
  }

  void _showLabel(BuildContext context, ImageLabel label) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        final theme = Theme.of(context);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label.text, style: theme.textTheme.titleLarge),
                if (label.detail case final detail? when detail.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(detail, style: theme.textTheme.bodyLarge),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Hotspot extends StatelessWidget {
  const _Hotspot({required this.label, required this.color, required this.onTap});

  /// 44pt touch target around a 24pt visible dot.
  static const size = 44.0;

  final ImageLabel label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // container: true so each hotspot is its own screen-reader node instead
    // of being merged into the image's label.
    return Semantics(
      container: true,
      button: true,
      label: context.l10n.labelHotspot(label.text),
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox.square(
          dimension: size,
          child: Center(
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: const [
                  BoxShadow(blurRadius: 6, color: Color(0x55000000)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.visual, this.showCaption = true});

  final CategoryVisual visual;
  final bool showCaption;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            visual.color.withValues(alpha: 0.30),
            visual.color.withValues(alpha: 0.10),
          ],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(visual.icon, size: 56, color: visual.color),
          if (showCaption) ...[
            const SizedBox(height: 8),
            Text(
              context.l10n.illustrationComingSoon,
              style: Theme.of(context)
                  .textTheme
                  .labelMedium
                  ?.copyWith(color: visual.color),
            ),
          ],
        ],
      ),
    );
  }
}
