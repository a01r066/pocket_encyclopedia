import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/route_names.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/field_guide.dart';
import '../providers/field_guides_providers.dart';
import '../widgets/guide_widgets.dart';

/// Every guide, plus guides saved on this device that are no longer
/// listed (or can't be listed while offline).
class FieldGuidesPage extends ConsumerWidget {
  const FieldGuidesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final guides = ref.watch(fieldGuidesProvider);
    final saved = ref.watch(guideDownloadsProvider.select((s) => s.saved));

    List<FieldGuide> savedOnly(List<FieldGuide> listed) => [
          for (final g in saved.values)
            if (g.id != offlineArticlesGuideId && !listed.any((l) => l.id == g.id))
              FieldGuide(
                id: g.id,
                title: g.title,
                description: g.description,
                articleIds: g.articleIds,
                free: g.free,
                version: g.version,
              ),
        ];

    Widget list(List<FieldGuide> items, {bool offline = false}) => RefreshIndicator(
          onRefresh: () => ref.refresh(fieldGuidesProvider.future),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Text(
                offline ? l10n.guidesOffline : l10n.guidesSubtitle,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              for (final g in items) _GuideRow(guide: g),
            ],
          ),
        );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.guidesTitle)),
      body: guides.hasError && saved.isNotEmpty
          ? list(savedOnly(const []), offline: true)
          : AsyncValueView(
              value: guides,
              onRetry: () => ref.invalidate(fieldGuidesProvider),
              loading: () => const ListSkeleton(rows: 3),
              data: (listed) => list([...listed, ...savedOnly(listed)]),
            ),
    );
  }
}

class _GuideRow extends StatelessWidget {
  const _GuideRow({required this.guide});

  final FieldGuide guide;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card.outlined(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => context.push(Routes.fieldGuide(guide.id)),
        child: Row(
          children: [
            SizedBox(width: 96, child: GuideCover(guide: guide, height: 96)),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(guide.title, style: theme.textTheme.titleMedium),
                    if (guide.description.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        guide.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                    const SizedBox(height: 6),
                    GuideStatusLabel(guide: guide),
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
