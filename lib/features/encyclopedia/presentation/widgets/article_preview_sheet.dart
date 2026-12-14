import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/contrast.dart';
import '../../../../core/routing/route_names.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/entities/article.dart';
import '../providers/encyclopedia_providers.dart';
import '../providers/reading_providers.dart';
import 'category_visuals.dart';

/// "What's on the other side of this link?" — a peek before leaving.
Future<void> showArticlePreview(BuildContext context, Article article) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _ArticlePreview(article: article),
    );

class _ArticlePreview extends ConsumerWidget {
  const _ArticlePreview({required this.article});

  final Article article;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final category = ref.watch(categoryProvider(article.categoryId));
    final visual = CategoryVisual.of(category, theme.colorScheme);
    final level = ref.watch(readingLevelProvider);
    // Start loading the full article and its picture now, so "Read" opens
    // instantly (the article then stays cached for a few minutes).
    ref.watch(articleProvider(article.id));
    if (article.hero?.imageUrl case final url? when url.isNotEmpty) {
      precacheImage(CachedNetworkImageProvider(url), context, onError: (_, _) {});
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(visual.icon, color: visual.color, size: 18),
                const SizedBox(width: 6),
                if (category != null)
                  Text(
                    category.title,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: readableOn(visual.color, theme.colorScheme.surfaceContainerLow),
                    ),
                  ),
                const Spacer(),
                Text(
                  l10n.articleReadingTime(article.readingMinutes),
                  style: theme.textTheme.labelMedium
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(article.title, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(article.summaryFor(level), style: theme.textTheme.bodyLarge),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                icon: const Icon(Icons.menu_book_outlined),
                label: Text(l10n.previewReadArticle),
                onPressed: () {
                  final router = GoRouter.of(context);
                  Navigator.of(context).pop();
                  router.push(Routes.article(article.id));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
