import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/appearance.dart';

import '../../../../l10n/l10n.dart';
import '../../../field_guides/data/guide_images.dart';
import '../../../field_guides/presentation/providers/field_guides_providers.dart';
import '../../domain/entities/article.dart';
import 'category_visuals.dart';
import 'picture_viewer.dart';

/// The article's main picture with tappable label hotspots
/// ("explore by image"). Without an image URL it draws a placeholder in the
/// category colour, so labels and layout can be reviewed before art exists.
class LabelledIllustration extends ConsumerWidget {
  const LabelledIllustration({
    super.key,
    required this.illustration,
    required this.visual,
    this.heroTag,
  });

  final Illustration illustration;
  final CategoryVisual visual;

  /// Shared with the full-screen viewer for a smooth zoom between them.
  final Object? heroTag;

  static const _aspectRatio = 4 / 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final savedUrls = ref.watch(savedImageUrlsProvider);
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final labels = illustration.labels;
    final hasImage = illustration.imageUrl?.isNotEmpty ?? false;
    final dim = ref.watch(appearanceProvider.select((a) => a.dimImages)) &&
        theme.brightness == Brightness.dark;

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
                    child: GestureDetector(
                      onTap: hasImage
                          ? () => showPictureViewer(context,
                              illustration: illustration,
                              visual: visual,
                              heroTag: heroTag,
                              saved: savedUrls.contains(illustration.imageUrl))
                          : null,
                      child: _maybeHero(
                        dimmed(
                          dim,
                          _image(
                            context,
                            (box.maxWidth * MediaQuery.devicePixelRatioOf(context)).round(),
                            saved: savedUrls.contains(illustration.imageUrl),
                          ),
                        ),
                      ),
                    ),
                  ),
                  for (final label in labels)
                    Positioned(
                      left: label.x * box.maxWidth - LabelHotspot.size / 2,
                      top: label.y * box.maxHeight - LabelHotspot.size / 2,
                      child: LabelHotspot(
                        label: label,
                        color: visual.color,
                        onTap: () => showLabelSheet(context, label),
                      ),
                    ),
                  if (hasImage)
                    Positioned(
                      right: 8,
                      bottom: 8,
                      child: IconButton.filledTonal(
                        tooltip: l10n.pictureViewerOpen,
                        icon: const Icon(Icons.open_in_full, size: 20),
                        onPressed: () => showPictureViewer(context,
                            illustration: illustration,
                            visual: visual,
                            heroTag: heroTag,
                            saved: savedUrls.contains(illustration.imageUrl)),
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

  Widget _maybeHero(Widget child) =>
      heroTag == null ? child : Hero(tag: heroTag!, child: child);

  /// Decoded at [cacheWidth] pixels (the size it's shown at), not the full
  /// file: less memory and smoother scrolling. The disk cache keeps it for
  /// offline reading.
  Widget _image(BuildContext context, int cacheWidth, {bool saved = false}) {
    final url = illustration.imageUrl;
    if (url == null || url.isEmpty) return _Placeholder(visual: visual);
    return CachedNetworkImage(
      imageUrl: url,
      // Pictures of downloaded field guides live in their own cache.
      cacheManager: saved ? fieldGuideImageCache : null,
      fit: BoxFit.cover,
      memCacheWidth: cacheWidth > 0 ? cacheWidth : null,
      fadeInDuration: const Duration(milliseconds: 150),
      placeholder: (_, _) => _Placeholder(visual: visual, showCaption: false),
      errorWidget: (_, _, _) => _Placeholder(visual: visual),
    );
  }
}

/// Darkens a picture slightly in the dark theme so it doesn't glare.
Widget dimmed(bool dim, Widget child) => dim
    ? ColorFiltered(
        colorFilter: ColorFilter.mode(Colors.black.withValues(alpha: 0.22), BlendMode.darken),
        child: child,
      )
    : child;

/// The detail sheet for a picture label.
void showLabelSheet(BuildContext context, ImageLabel label) {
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

/// A tappable dot on a picture label.
class LabelHotspot extends StatelessWidget {
  const LabelHotspot({super.key, required this.label, required this.color, required this.onTap});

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
