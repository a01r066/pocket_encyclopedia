import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/route_names.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../../l10n/l10n.dart';
import '../../../encyclopedia/domain/entities/article.dart';
import '../../../encyclopedia/presentation/providers/encyclopedia_providers.dart';
import '../../../encyclopedia/presentation/widgets/category_visuals.dart';
import '../providers/pictures_providers.dart';

/// Explore by picture: every labelled illustration, to tap around in.
class PicturesPage extends ConsumerWidget {
  const PicturesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final pictures = ref.watch(pictureArticlesProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.picturesTitle)),
      body: AsyncValueView(
        value: pictures,
        onRetry: () => ref.invalidate(pictureArticlesProvider),
        loading: () => const ListSkeleton(rows: 4),
        data: (list) => list.isEmpty
            ? MessageView(icon: Icons.image_search, message: l10n.picturesEmpty)
            : GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 260,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.92,
                ),
                itemCount: list.length,
                itemBuilder: (_, i) => PictureCard(article: list[i]),
              ),
      ),
    );
  }
}

class PictureCard extends ConsumerWidget {
  const PictureCard({super.key, required this.article});

  final Article article;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final visual = CategoryVisual.of(ref.watch(categoryProvider(article.categoryId)), theme.colorScheme);
    final hero = article.hero!;
    return Card.outlined(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(Routes.picture(article.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(aspectRatio: 4 / 3, child: PictureThumb(illustration: hero, visual: visual)),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(article.title,
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 2),
                  Text(
                    canPlayFindIt(article)
                        ? l10n.picturesLabelsAndGame(hero.labels.length)
                        : l10n.picturesLabels(hero.labels.length),
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The picture, or a coloured panel with the category icon until there is
/// one.
class PictureThumb extends StatelessWidget {
  const PictureThumb({super.key, required this.illustration, required this.visual});

  final Illustration illustration;
  final CategoryVisual visual;

  @override
  Widget build(BuildContext context) {
    final placeholder = ColoredBox(
      color: visual.color.withValues(alpha: 0.12),
      child: Center(child: Icon(visual.icon, size: 40, color: visual.color)),
    );
    final url = illustration.imageUrl;
    if (url == null || url.isEmpty) return placeholder;
    return LayoutBuilder(
      builder: (context, c) => CachedNetworkImage(
        imageUrl: url,
        fit: BoxFit.cover,
        memCacheWidth: c.maxWidth.isFinite ? (c.maxWidth * MediaQuery.devicePixelRatioOf(context)).round() : null,
        placeholder: (_, _) => placeholder,
        errorWidget: (_, _, _) => placeholder,
      ),
    );
  }
}
