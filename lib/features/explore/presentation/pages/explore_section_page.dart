import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/route_names.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/responsive.dart';
import '../../../../l10n/l10n.dart';
import '../../../encyclopedia/presentation/pages/explore_page.dart' show exploreSectionTitle;
import '../../../encyclopedia/presentation/widgets/article_cards.dart';
import '../../domain/explore_models.dart';
import '../providers/explore_providers.dart';

/// One Explore section as a grid (`/explore/editors-picks` …).
class ExploreSectionPage extends ConsumerWidget {
  const ExploreSectionPage({super.key, required this.section});

  final ExploreSection section;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final articles = ref.watch(exploreSectionProvider(section));
    return Scaffold(
      appBar: AppBar(title: Text(exploreSectionTitle(l10n, section))),
      body: AsyncValueView(
        value: articles,
        onRetry: () => ref.invalidate(exploreSectionProvider(section)),
        data: (list) => list.isEmpty
            ? MessageView(icon: Icons.auto_stories_outlined, message: l10n.exploreSectionEmpty)
            : CustomScrollView(
                slivers: [
                  SliverPageBody(
                    vertical: const EdgeInsets.symmetric(vertical: Space.lg),
                    sliver: SliverGrid.builder(
                      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 300,
                        mainAxisSpacing: Space.md,
                        crossAxisSpacing: Space.md,
                        mainAxisExtent: 288,
                      ),
                      itemCount: list.length,
                      itemBuilder: (context, i) => ArticleCard(
                        article: list[i],
                        width: null,
                        onTap: () => context.push(Routes.article(list[i].id)),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
