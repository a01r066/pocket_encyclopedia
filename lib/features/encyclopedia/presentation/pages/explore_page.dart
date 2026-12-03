import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/error/failure_message.dart';
import '../../../../core/routing/route_names.dart';
import '../../../../core/widgets/app_logo.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../l10n/l10n.dart';
import '../../../auth/presentation/widgets/account_button.dart';
import '../../../today/presentation/providers/today_providers.dart';
import '../../../today/presentation/widgets/today_section.dart';
import '../providers/encyclopedia_providers.dart';
import '../widgets/category_card.dart';

class ExplorePage extends ConsumerWidget {
  const ExplorePage({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    // A new todayKey also re-reads the daily pick (e.g. after midnight).
    ref.invalidate(todayKeyProvider);
    ref.invalidate(dailyPickProvider);
    ref.invalidate(categoriesProvider);
    try {
      await Future.wait([
        ref.read(categoriesProvider.future),
        ref.read(dailyPickProvider.future),
      ]);
    } catch (_) {
      // Errors are shown inline by each section.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final categories = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppLogo(height: 30),
            const SizedBox(width: 10),
            Flexible(child: Text(l10n.appTitle, overflow: TextOverflow.ellipsis)),
          ],
        ),
        actions: const [AccountButton()],
      ),
      body: RefreshIndicator(
        onRefresh: () => _refresh(ref),
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.exploreHeading,
                        style: theme.textTheme.headlineMedium),
                    const SizedBox(height: 6),
                    Text(
                      l10n.exploreSubheading,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SliverPadding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
              sliver: SliverToBoxAdapter(child: TodaySection()),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              sliver: SliverToBoxAdapter(
                child: Text(
                  l10n.browseSubjects,
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            switch (categories) {
              AsyncValue(:final value?) => SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  sliver: SliverGrid.builder(
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 240,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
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
          ],
        ),
      ),
    );
  }
}
