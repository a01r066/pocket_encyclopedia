import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/entities/article.dart';
import '../providers/encyclopedia_providers.dart';
import 'category_visuals.dart';

/// Picture for an article card: the hero image, or the category's colour
/// and icon while there is none (the seed has no pictures yet).
class ArticleArt extends ConsumerWidget {
  const ArticleArt({super.key, required this.article, this.iconSize = 40});

  final Article article;
  final double iconSize;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final visual = CategoryVisual.of(ref.watch(categoryProvider(article.categoryId)), scheme);
    final url = article.hero?.imageUrl;
    final fallback = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.alphaBlend(visual.color.withValues(alpha: 0.22), scheme.surface),
            Color.alphaBlend(visual.color.withValues(alpha: 0.42), scheme.surface),
          ],
        ),
      ),
      child: Center(
        child: Icon(visual.icon, size: iconSize, color: visual.color),
      ),
    );
    if (url == null || url.isEmpty) return fallback;
    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      memCacheWidth: 900,
      placeholder: (_, _) => fallback,
      errorWidget: (_, _, _) => fallback,
    );
  }
}

/// Category name in small caps-like gold-ink text, used as a kicker.
class CategoryKicker extends ConsumerWidget {
  const CategoryKicker({super.key, required this.categoryId});
  final String categoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final title = ref.watch(categoryProvider(categoryId))?.title;
    if (title == null) return const SizedBox.shrink();
    return Text(
      title.toUpperCase(),
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        color: context.palette.goldInk,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.1,
      ),
    );
  }
}

/// Large editorial card for the featured article.
class FeaturedArticleCard extends StatelessWidget {
  const FeaturedArticleCard({super.key, required this.article, required this.onTap, this.label});

  final Article article;
  final VoidCallback onTap;

  /// Kicker above the title, e.g. "Featured".
  final String? label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, c) {
        final wide = c.maxWidth >= 720;
        final art = ClipRRect(
          borderRadius: BorderRadius.circular(Radii.hero),
          child: AspectRatio(
            aspectRatio: wide ? 4 / 3 : 16 / 9,
            child: ArticleArt(article: article, iconSize: 64),
          ),
        );
        final text = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (label != null)
              Padding(
                padding: const EdgeInsets.only(bottom: Space.sm),
                child: Text(
                  label!,
                  style: theme.textTheme.labelLarge?.copyWith(color: context.palette.brandInk),
                ),
              ),
            CategoryKicker(categoryId: article.categoryId),
            const SizedBox(height: Space.xs),
            Text(article.title, style: wide ? theme.textTheme.headlineMedium : theme.textTheme.headlineSmall),
            const SizedBox(height: Space.sm),
            Text(
              article.summary,
              maxLines: wide ? 5 : 3,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: Space.md),
            Text(
              context.l10n.articleReadingTime(article.readingMinutes),
              style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        );
        return Semantics(
          button: true,
          child: Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.all(Space.md),
                child: wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(flex: 5, child: art),
                          const SizedBox(width: Space.xxl),
                          Expanded(flex: 4, child: text),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          art,
                          Padding(
                            padding: const EdgeInsets.fromLTRB(Space.xs, Space.lg, Space.xs, Space.sm),
                            child: text,
                          ),
                        ],
                      ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Compact card for carousels and grids.
class ArticleCard extends StatelessWidget {
  const ArticleCard({super.key, required this.article, required this.onTap, this.width = 220});

  final Article article;
  final VoidCallback onTap;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: width,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(aspectRatio: 16 / 10, child: ArticleArt(article: article)),
              Padding(
                padding: const EdgeInsets.fromLTRB(Space.md, Space.md, Space.md, Space.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CategoryKicker(categoryId: article.categoryId),
                    const SizedBox(height: Space.xs),
                    Text(
                      article.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontFamily: FontFamilies.serif,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: Space.xs),
                    Text(
                      article.summary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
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

/// Horizontal list of [ArticleCard]s.
class ArticleCarousel extends StatelessWidget {
  const ArticleCarousel({super.key, required this.articles, required this.onOpen});

  final List<Article> articles;
  final void Function(Article) onOpen;

  @override
  Widget build(BuildContext context) => SizedBox(
    // Picture and padding stay fixed; the text part grows with the reader's
    // text size (288 at 100 %).
    height: 166 + 122 * MediaQuery.textScalerOf(context).scale(16) / 16,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      itemCount: articles.length,
      separatorBuilder: (_, _) => const SizedBox(width: Space.md),
      itemBuilder: (context, i) => ArticleCard(
        article: articles[i],
        onTap: () => onOpen(articles[i]),
      ),
    ),
  );
}
