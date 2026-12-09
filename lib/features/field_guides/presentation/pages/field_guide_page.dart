import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/error/failure_message.dart';
import '../../../../core/routing/route_names.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../../l10n/l10n.dart';
import '../../../encyclopedia/presentation/widgets/article_tile.dart';
import '../../domain/field_guide.dart';
import '../providers/field_guides_providers.dart';
import '../widgets/guide_widgets.dart';

class FieldGuidePage extends ConsumerWidget {
  const FieldGuidePage({super.key, required this.guideId});

  final String guideId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final guide = ref.watch(fieldGuideProvider(guideId));
    return Scaffold(
      appBar: AppBar(title: Text(guide.value?.title ?? l10n.guidesTitle)),
      body: AsyncValueView(
        value: guide,
        onRetry: () => ref.invalidate(fieldGuideProvider(guideId)),
        loading: () => const ListSkeleton(rows: 4),
        data: (g) => g == null
            ? Center(child: Text(l10n.errorNotFound))
            : _GuideBody(guide: g),
      ),
    );
  }
}

class _GuideBody extends ConsumerWidget {
  const _GuideBody({required this.guide});

  final FieldGuide guide;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final articles = ref.watch(guideArticlesProvider(guide.id));
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: GuideCover(guide: guide, height: 170),
        ),
        const SizedBox(height: 16),
        if (guide.description.isNotEmpty)
          Text(guide.description, style: theme.textTheme.bodyLarge),
        const SizedBox(height: 8),
        GuideStatusLabel(guide: guide),
        const SizedBox(height: 16),
        _GuideActions(guide: guide),
        const SizedBox(height: 24),
        Text(l10n.guideInThisGuide, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        // Inside this ListView, so plain widgets rather than another
        // scrolling list or full-page message.
        switch (articles) {
          AsyncValue(:final value?) => Column(
              children: [
                for (final a in value)
                  ArticleTile(
                    title: a.title,
                    categoryId: a.categoryId,
                    subtitle: a.summary,
                    onTap: () => context.push(Routes.article(a.id)),
                  ),
              ],
            ),
          AsyncError(:final error) => Column(
              children: [
                Text(errorMessageFor(error, l10n), textAlign: TextAlign.center),
                TextButton(
                  onPressed: () => ref.invalidate(guideArticlesProvider(guide.id)),
                  child: Text(l10n.retry),
                ),
              ],
            ),
          _ => const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
        },
      ],
    );
  }
}

class _GuideActions extends ConsumerWidget {
  const _GuideActions({required this.guide});

  final FieldGuide guide;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final status = guideStatus(ref, guide);
    final progress = ref.watch(guideDownloadsProvider.select((s) => s.progress[guide.id]));
    final remove = TextButton.icon(
      onPressed: () => ref.read(guideDownloadsProvider.notifier).remove(guide.id),
      icon: const Icon(Icons.delete_outline),
      label: Text(l10n.guideRemove),
    );
    return switch (status) {
      GuideStatus.locked => FilledButton.icon(
          onPressed: () => downloadGuide(context, ref, guide),
          icon: const Icon(Icons.workspace_premium),
          label: Text(l10n.guideUnlock),
        ),
      GuideStatus.available => FilledButton.icon(
          onPressed: () => downloadGuide(context, ref, guide),
          icon: const Icon(Icons.download_for_offline_outlined),
          label: Text(l10n.guideDownload),
        ),
      GuideStatus.downloading => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LinearProgressIndicator(
              value: progress,
              semanticsLabel: l10n.guideDownloading,
              semanticsValue: progress == null ? null : '${(progress * 100).round()}%',
            ),
            const SizedBox(height: 8),
            Text(l10n.guideDownloading, textAlign: TextAlign.center),
          ],
        ),
      GuideStatus.updateAvailable => Wrap(
          spacing: 8,
          children: [
            FilledButton.icon(
              onPressed: () => downloadGuide(context, ref, guide),
              icon: const Icon(Icons.update),
              label: Text(l10n.guideUpdate),
            ),
            remove,
          ],
        ),
      GuideStatus.saved => Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [Text(l10n.guideSavedHint), remove],
        ),
    };
  }
}
