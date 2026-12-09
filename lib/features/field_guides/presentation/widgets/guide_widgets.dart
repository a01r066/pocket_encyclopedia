import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/route_names.dart';
import '../../../../l10n/l10n.dart';
import '../../../premium/presentation/providers/premium_providers.dart';
import '../../../premium/presentation/widgets/premium_entry.dart';
import '../../data/guide_images.dart';
import '../../domain/field_guide.dart';
import '../providers/field_guides_providers.dart';

/// Where a guide stands on this device.
enum GuideStatus { available, locked, downloading, saved, updateAvailable }

GuideStatus guideStatus(WidgetRef ref, FieldGuide guide) {
  final downloads = ref.watch(guideDownloadsProvider);
  if (downloads.progress.containsKey(guide.id)) return GuideStatus.downloading;
  final premium = ref.watch(isPremiumProvider);
  final saved = downloads.saved[guide.id];
  if (!guide.free && !premium) return GuideStatus.locked;
  if (saved == null) return GuideStatus.available;
  return saved.isOlderThan(guide) ? GuideStatus.updateAvailable : GuideStatus.saved;
}

/// Downloads, updates or (for Premium guides without Premium) opens the
/// paywall. Shows a message when a download fails.
Future<void> downloadGuide(BuildContext context, WidgetRef ref, FieldGuide guide) async {
  final notifier = ref.read(guideDownloadsProvider.notifier);
  if (!notifier.canDownload(guide)) {
    await openPremium(context, reason: PremiumReason.fieldGuides);
    return;
  }
  final ok = await notifier.download(guide);
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.guideDownloadFailed)),
    );
    notifier.clearFailure();
  }
}

/// Cover picture, or a coloured panel with a book icon.
class GuideCover extends ConsumerWidget {
  const GuideCover({super.key, required this.guide, this.height = 110});

  final FieldGuide guide;
  final double height;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final placeholder = ColoredBox(
      color: scheme.secondaryContainer,
      child: Center(
        child: Icon(Icons.menu_book, size: height * 0.4, color: scheme.onSecondaryContainer),
      ),
    );
    final url = guide.coverUrl;
    if (url == null) return SizedBox(height: height, width: double.infinity, child: placeholder);
    final offline = ref.watch(savedImageUrlsProvider).contains(url);
    return SizedBox(
      height: height,
      width: double.infinity,
      child: LayoutBuilder(
        builder: (context, c) => CachedNetworkImage(
          imageUrl: url,
          cacheManager: offline ? fieldGuideImageCache : null,
          fit: BoxFit.cover,
          memCacheWidth: c.maxWidth.isFinite
              ? (c.maxWidth * MediaQuery.devicePixelRatioOf(context)).round()
              : null,
          placeholder: (_, _) => placeholder,
          errorWidget: (_, _, _) => placeholder,
        ),
      ),
    );
  }
}

/// A short line saying where a guide stands.
class GuideStatusLabel extends ConsumerWidget {
  const GuideStatusLabel({super.key, required this.guide});

  final FieldGuide guide;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final count = l10n.guideArticleCount(guide.articleIds.length);
    final status = guideStatus(ref, guide);
    final (IconData? icon, String? text) = switch (status) {
      GuideStatus.saved => (Icons.offline_pin, l10n.guideSaved),
      GuideStatus.updateAvailable => (Icons.update, l10n.guideUpdateAvailable),
      GuideStatus.downloading => (Icons.downloading, l10n.guideDownloading),
      GuideStatus.available => (null, guide.free ? l10n.guideFree : null),
      GuideStatus.locked => (null, null),
    };
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(count, style: theme.textTheme.bodySmall),
        if (status == GuideStatus.locked) const PremiumBadge(),
        if (icon != null) Icon(icon, size: 14, color: theme.colorScheme.primary),
        if (text != null)
          Text(
            text,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.primary),
          ),
      ],
    );
  }
}

/// A guide card for horizontal lists.
class GuideCard extends StatelessWidget {
  const GuideCard({super.key, required this.guide, this.width = 200});

  final FieldGuide guide;
  final double width;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: width,
      child: Card.outlined(
        clipBehavior: Clip.antiAlias,
        margin: EdgeInsets.zero,
        child: InkWell(
          onTap: () => context.push(Routes.fieldGuide(guide.id)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GuideCover(guide: guide, height: 96),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      guide.title,
                      style: theme.textTheme.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    GuideStatusLabel(guide: guide),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
