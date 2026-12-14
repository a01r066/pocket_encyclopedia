import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/route_names.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/responsive.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../../l10n/l10n.dart';
import '../../../encyclopedia/domain/entities/article.dart';
import '../../../encyclopedia/domain/entities/category.dart';
import '../../../encyclopedia/presentation/providers/encyclopedia_providers.dart';
import '../../../encyclopedia/presentation/widgets/article_cards.dart';
import '../../domain/periods.dart';
import '../providers/atlas_providers.dart';
import '../widgets/subject_filter.dart';

/// Every dated article in order, in periods (EP-033). [focusId] scrolls to
/// one article (from "On the timeline" in an article).
class TimelinePage extends ConsumerStatefulWidget {
  const TimelinePage({super.key, this.focusId});
  final String? focusId;

  @override
  ConsumerState<TimelinePage> createState() => _TimelinePageState();
}

class _TimelinePageState extends ConsumerState<TimelinePage> {
  final _keys = <Object, GlobalKey>{};
  bool _focused = false;

  GlobalKey _key(Object id) => _keys.putIfAbsent(id, GlobalKey.new);

  @override
  void didUpdateWidget(TimelinePage old) {
    super.didUpdateWidget(old);
    if (old.focusId != widget.focusId) _focused = false;
  }

  void _scrollTo(Object id) {
    final target = _keys[id]?.currentContext;
    if (target != null) Scrollable.ensureVisible(target, duration: const Duration(milliseconds: 350), alignment: 0.1);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final articles = ref.watch(datedArticlesProvider);
    final tree = ref.watch(categoriesProvider).value ?? const <Category>[];
    final subject = ref.watch(atlasSubjectProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.timelineTitle)),
      body: AsyncValueView(
        value: articles,
        onRetry: () => ref.invalidate(datedArticlesProvider),
        loading: () => const ListSkeleton(),
        data: (all) {
          if (all.isEmpty) return MessageView(icon: Icons.timeline, message: l10n.timelineEmpty);
          final groups = groupByPeriod(inSubject(all, subject, tree));
          String periodLabel(Period p) =>
              p.label(bce: l10n.timelineBce, before: l10n.timelineBefore, since: l10n.timelineSince);
          if (!_focused && widget.focusId != null) {
            _focused = true;
            WidgetsBinding.instance.addPostFrameCallback((_) => _scrollTo(widget.focusId!));
          }
          return SingleChildScrollView(
            child: PageBody(
              maxWidth: Layout.readingColumn,
              padding: EdgeInsets.zero,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SubjectFilter(articles: all),
                  if (groups.length > 1)
                    SizedBox(
                      height: 48,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        children: [
                          for (final (p, _) in groups)
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ActionChip(label: Text(periodLabel(p)), onPressed: () => _scrollTo(p)),
                            ),
                        ],
                      ),
                    ),
                  for (final (p, list) in groups) ...[
                    Padding(
                      key: _key(p),
                      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                      child: Semantics(
                        header: true,
                        child: Text(periodLabel(p), style: Theme.of(context).textTheme.titleLarge),
                      ),
                    ),
                    for (final (i, a) in list.indexed)
                      _Entry(
                        key: _key(a.id),
                        article: a,
                        last: i == list.length - 1,
                        highlighted: a.id == widget.focusId,
                        onTap: () => context.push(Routes.article(a.id)),
                      ),
                  ],
                  const SizedBox(height: 32),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Entry extends StatelessWidget {
  const _Entry({super.key, required this.article, required this.last, required this.highlighted, required this.onTap});

  final Article article;
  final bool last;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;
    final when = article.when!;
    final date = when.display(bce: context.l10n.timelineBce);
    return InkWell(
      onTap: onTap,
      child: Container(
        color: highlighted ? palette.brandContainer.withValues(alpha: 0.5) : null,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // The line and dot.
              SizedBox(
                width: 20,
                child: Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    Positioned(
                      top: 0,
                      bottom: last ? null : 0,
                      height: last ? 20 : null,
                      child: Container(width: 2, color: palette.border),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 14),
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: highlighted ? palette.brand : theme.colorScheme.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(date, style: theme.textTheme.labelLarge?.copyWith(color: palette.goldInk)),
                      const SizedBox(height: 2),
                      Text(article.title, style: theme.textTheme.titleMedium),
                      if (article.subtitle ?? article.summary case final line when line.isNotEmpty)
                        Text(
                          line,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                      const SizedBox(height: 4),
                      CategoryKicker(categoryId: article.categoryId),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
