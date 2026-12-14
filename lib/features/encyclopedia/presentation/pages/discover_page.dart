import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/route_names.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_logo.dart';
import '../../../../core/widgets/responsive.dart';
import '../../../../l10n/l10n.dart';
import '../../../explore/presentation/providers/explore_providers.dart';
import '../../../field_guides/presentation/providers/field_guides_providers.dart';
import '../../../field_guides/presentation/widgets/field_guides_section.dart';
import '../../../paths/presentation/providers/paths_providers.dart';
import '../../../paths/presentation/widgets/paths_section.dart';
import '../../../profiles/presentation/providers/profiles_providers.dart';
import '../../../profiles/presentation/widgets/profile_avatar.dart';
import '../../../profiles/presentation/widgets/profile_switcher.dart';
import '../../../progress/presentation/widgets/streak_widgets.dart';
import '../../../today/presentation/providers/today_providers.dart';
import '../../../today/presentation/widgets/today_section.dart';
import '../../../../core/widgets/section_header.dart';
import '../providers/connections_providers.dart';
import '../widgets/article_cards.dart';
import 'article_page.dart' show openSurprise;

/// The home tab: a calm, finite page for today. A greeting for the current
/// reader, the featured article, Today (curiosity, question, continue
/// reading), learning paths and field guides. Browsing lives on Explore.
class DiscoverPage extends ConsumerWidget {
  const DiscoverPage({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    // A new todayKey also re-reads the daily pick (e.g. after midnight).
    ref.invalidate(todayKeyProvider);
    ref.invalidate(dailyPickProvider);
    ref.invalidate(exploreConfigProvider);
    try {
      await Future.wait([
        ref.read(dailyPickProvider.future),
        ref.refresh(fieldGuidesProvider.future),
        ref.refresh(pathsProvider.future),
      ]);
    } catch (_) {
      // Errors are shown inline by each section.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final reader = ref.watch(activeProfileProvider);
    final featured = ref.watch(featuredArticleProvider).value;
    final name = profileName(context, reader);

    return Scaffold(
      appBar: AppBar(
        title: context.useRail
            ? null
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AppLogo(height: 28),
                  const SizedBox(width: 10),
                  Flexible(child: Text(l10n.appTitle, overflow: TextOverflow.ellipsis)),
                ],
              ),
        actions: [
          IconButton(
            tooltip: l10n.surpriseMe,
            icon: const Icon(Icons.casino_outlined),
            onPressed: () => openSurprise(context, ref),
          ),
          const ProfileButton(),
          const SizedBox(width: Space.xs),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => _refresh(ref),
        child: CustomScrollView(
          slivers: [
            SliverPageBody(
              maxWidth: 1100,
              vertical: const EdgeInsets.only(top: Space.sm, bottom: Space.xxl),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.discoverGreeting(name), style: theme.textTheme.headlineMedium),
                    const SizedBox(height: 6),
                    Text(
                      l10n.discoverSubheading,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const StreakChip(),
                    if (featured != null) ...[
                      const SizedBox(height: Space.xl),
                      FeaturedArticleCard(
                        article: featured,
                        label: l10n.exploreFeatured,
                        onTap: () => context.push(Routes.article(featured.id)),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SliverPageBody(
              maxWidth: 1100,
              vertical: EdgeInsets.only(bottom: Space.lg),
              sliver: SliverToBoxAdapter(child: TodaySection()),
            ),
            const _BecauseYouRead(),
            const SliverPageBody(
              maxWidth: 1100,
              sliver: SliverToBoxAdapter(child: PathsSection()),
            ),
            const SliverPageBody(
              maxWidth: 1100,
              vertical: EdgeInsets.only(bottom: Space.x3),
              sliver: SliverToBoxAdapter(child: FieldGuidesSection()),
            ),
          ],
        ),
      ),
    );
  }
}


/// "Because you read …": unread articles linked to the latest one read
/// (EP-037). Hidden without reading history.
class _BecauseYouRead extends ConsumerWidget {
  const _BecauseYouRead();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final picks = ref.watch(becauseYouReadProvider).value;
    if (picks == null) return const SliverToBoxAdapter(child: SizedBox.shrink());
    final (title, articles) = picks;
    return SliverPageBody(
      maxWidth: 1100,
      vertical: const EdgeInsets.only(bottom: Space.x3),
      sliver: SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(title: context.l10n.becauseYouRead(title)),
            ArticleCarousel(articles: articles, onOpen: (a) => context.push(Routes.article(a.id))),
          ],
        ),
      ),
    );
  }
}
