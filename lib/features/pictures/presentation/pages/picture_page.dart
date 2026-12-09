import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/route_names.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../../l10n/l10n.dart';
import '../../../encyclopedia/presentation/providers/encyclopedia_providers.dart';
import '../../../encyclopedia/presentation/widgets/category_visuals.dart';
import '../../../encyclopedia/presentation/widgets/labelled_illustration.dart';
import '../providers/pictures_providers.dart';

/// One picture to explore: tap its labels, play "find it", or read on.
class PicturePage extends ConsumerWidget {
  const PicturePage({super.key, required this.articleId});

  final String articleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final article = ref.watch(articleProvider(articleId));
    return Scaffold(
      appBar: AppBar(title: Text(article.value?.title ?? l10n.picturesTitle)),
      body: AsyncValueView(
        value: article,
        onRetry: () => ref.invalidate(articleProvider(articleId)),
        loading: () => const ArticleSkeleton(),
        data: (a) {
          final theme = Theme.of(context);
          final visual = CategoryVisual.of(ref.watch(categoryProvider(a.categoryId)), theme.colorScheme);
          final hero = a.hero;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Text(l10n.picturesTapHint, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 12),
              if (hero != null)
                LabelledIllustration(illustration: hero, visual: visual, heroTag: 'picture-page-${a.id}'),
              const SizedBox(height: 20),
              if (canPlayFindIt(a)) ...[
                FilledButton.icon(
                  onPressed: () => context.push(Routes.findIt(a.id)),
                  icon: const Icon(Icons.ads_click),
                  label: Text(l10n.findItPlay),
                ),
                const SizedBox(height: 8),
              ],
              OutlinedButton.icon(
                onPressed: () => context.push(Routes.article(a.id)),
                icon: const Icon(Icons.menu_book_outlined),
                label: Text(l10n.answerReadMore),
              ),
            ],
          );
        },
      ),
    );
  }
}
