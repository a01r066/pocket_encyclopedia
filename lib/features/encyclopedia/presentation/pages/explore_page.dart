import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/error/failure_message.dart';
import '../../../../core/routing/route_names.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/responsive.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../l10n/l10n.dart';
import '../../../collections/presentation/providers/collections_providers.dart';
import '../../../collections/presentation/widgets/collection_card.dart';
import '../../../explore/domain/explore_models.dart';
import '../../../explore/presentation/providers/explore_providers.dart';
import '../../domain/entities/category.dart';
import '../providers/encyclopedia_providers.dart';
import '../widgets/article_cards.dart';
import '../widgets/category_card.dart';

/// Browsing: every subject, then editor-chosen and live sections (editors'
/// picks, trending, recently updated) and the other ways in (pictures,
/// quizzes, field guides).
class ExplorePage extends ConsumerWidget {
  const ExplorePage({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(categoriesProvider);
    ref.invalidate(exploreConfigProvider);
    ref.invalidate(collectionsProvider);
    for (final s in ExploreSection.values) {
      ref.invalidate(exploreSectionProvider(s));
    }
    try {
      await ref.read(categoriesProvider.future);
    } catch (_) {
      // Shown inline.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final categories = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabExplore)),
      body: RefreshIndicator(
        onRefresh: () => _refresh(ref),
        child: CustomScrollView(
          slivers: [
            SliverPageBody(
              vertical: const EdgeInsets.only(top: Space.xs, bottom: Space.lg),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.exploreHeading, style: theme.textTheme.headlineSmall),
                    const SizedBox(height: Space.xs),
                    Text(
                      l10n.exploreSubheading,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: Space.xl),
                    SectionHeader(title: l10n.browseSubjects),
                  ],
                ),
              ),
            ),
            switch (categories.whenData((all) => all.topLevel)) {
              AsyncValue(:final value?) => SliverPageBody(
                vertical: const EdgeInsets.only(bottom: Space.x3),
                sliver: SliverGrid.builder(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 240,
                    mainAxisSpacing: Space.md,
                    crossAxisSpacing: Space.md,
                    childAspectRatio: 0.95,
                  ),
                  itemCount: value.length,
                  itemBuilder: (context, i) => CategoryCard(
                    category: value[i],
                    onTap: () => context.go(Routes.category(value[i].id)),
                  ),
                ),
              ),
              AsyncError(:final error) => SliverToBoxAdapter(
                child: MessageView(
                  icon: Icons.cloud_off_outlined,
                  message: errorMessageFor(error, l10n),
                  actionLabel: l10n.retry,
                  onAction: () => ref.invalidate(categoriesProvider),
                ),
              ),
              _ => const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),
            },
            const _SectionCarousel(section: ExploreSection.editorsPicks),
            const _CollectionsCarousel(),
            const _SectionCarousel(section: ExploreSection.trending),
            const _SectionCarousel(section: ExploreSection.recentlyUpdated),
            SliverPageBody(
              vertical: const EdgeInsets.only(bottom: Space.x4),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionHeader(title: l10n.exploreMoreWays),
                    Wrap(
                      spacing: Space.md,
                      runSpacing: Space.md,
                      children: [
                        _WayIn(
                          icon: Icons.image_search,
                          title: l10n.picturesTitle,
                          subtitle: l10n.picturesSubtitle,
                          onTap: () => context.push(Routes.pictures),
                        ),
                        _WayIn(
                          icon: Icons.quiz_outlined,
                          title: l10n.quizzesTitle,
                          subtitle: l10n.exploreQuizzesSubtitle,
                          onTap: () => context.push(Routes.quizzes),
                        ),
                        _WayIn(
                          icon: Icons.timeline,
                          title: l10n.timelineTitle,
                          subtitle: l10n.timelineSubtitle,
                          onTap: () => context.push(Routes.timeline),
                        ),
                        _WayIn(
                          icon: Icons.public,
                          title: l10n.mapTitle,
                          subtitle: l10n.mapSubtitle,
                          onTap: () => context.push(Routes.map),
                        ),
                        _WayIn(
                          icon: Icons.backpack_outlined,
                          title: l10n.guidesTitle,
                          subtitle: l10n.guidesSubtitle,
                          onTap: () => context.push(Routes.fieldGuides),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String exploreSectionTitle(AppLocalizations l10n, ExploreSection s) => switch (s) {
  ExploreSection.featured => l10n.exploreFeatured,
  ExploreSection.trending => l10n.exploreTrending,
  ExploreSection.recentlyUpdated => l10n.exploreRecentlyUpdated,
  ExploreSection.editorsPicks => l10n.exploreEditorsPicks,
};

/// A section as a carousel; hidden while empty (e.g. no trending data yet)
/// and while loading, so the page never jumps between skeletons.
class _SectionCarousel extends ConsumerWidget {
  const _SectionCarousel({required this.section});
  final ExploreSection section;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final articles = ref.watch(exploreSectionProvider(section)).value ?? const [];
    if (articles.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());
    final l10n = context.l10n;
    return SliverPageBody(
      vertical: const EdgeInsets.only(bottom: Space.x3),
      sliver: SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: exploreSectionTitle(l10n, section),
              onSeeAll: articles.length > 1 ? () => context.go(Routes.exploreSection(section.wire)) : null,
            ),
            ArticleCarousel(
              articles: articles,
              onOpen: (a) => context.push(Routes.article(a.id)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Editor-made reading lists; hidden until there is one.
class _CollectionsCarousel extends ConsumerWidget {
  const _CollectionsCarousel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(collectionsProvider).value ?? const [];
    if (list.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());
    final l10n = context.l10n;
    return SliverPageBody(
      vertical: const EdgeInsets.only(bottom: Space.x3),
      sliver: SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: l10n.collectionsTitle,
              subtitle: l10n.collectionsSubtitle,
              onSeeAll: () => context.push(Routes.collections),
            ),
            SizedBox(
              height: 300,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                itemCount: list.length,
                separatorBuilder: (_, _) => const SizedBox(width: Space.md),
                itemBuilder: (context, i) => CollectionCard(
                  collection: list[i],
                  onTap: () => context.push(Routes.collection(list[i].id)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WayIn extends StatelessWidget {
  const _WayIn({required this.icon, required this.title, required this.subtitle, required this.onTap});

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420, minWidth: 260),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(Space.lg),
            child: Row(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: palette.brandContainer,
                    borderRadius: BorderRadius.circular(Radii.input),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Icon(icon, color: palette.onBrandContainer),
                  ),
                ),
                const SizedBox(width: Space.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: theme.colorScheme.onSurfaceVariant),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
