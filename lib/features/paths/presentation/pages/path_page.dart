import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/error/failure_message.dart';
import '../../../../core/routing/route_names.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../../l10n/l10n.dart';
import '../../../encyclopedia/domain/entities/article.dart';
import '../../../encyclopedia/presentation/providers/encyclopedia_providers.dart';
import '../../../encyclopedia/presentation/widgets/category_visuals.dart';
import '../../../premium/presentation/widgets/premium_entry.dart';
import '../../domain/learning_path.dart';
import '../providers/paths_providers.dart';

class PathPage extends ConsumerWidget {
  const PathPage({super.key, required this.pathId});

  final String pathId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final path = ref.watch(pathProvider(pathId));
    return Scaffold(
      appBar: AppBar(title: Text(path.value?.title ?? context.l10n.pathsTitle)),
      body: AsyncValueView(
        value: path,
        onRetry: () => ref.invalidate(pathsProvider),
        loading: () => const ListSkeleton(rows: 4),
        data: (p) => _PathBody(path: p),
      ),
    );
  }
}

class _PathBody extends ConsumerWidget {
  const _PathBody({required this.path});

  final LearningPath path;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final visual = CategoryVisual.of(
      path.categoryId == null ? null : ref.watch(categoryProvider(path.categoryId!)),
      theme.colorScheme,
    );
    final progress = watchPathProgress(ref, path);
    final locked = !canFollowPath(ref, path);
    final articles = ref.watch(pathArticlesProvider(path.id));
    final byId = {for (final a in articles.value ?? const <Article>[]) a.id: a};

    void open(String articleId) => locked
        ? openPremium(context, reason: PremiumReason.paths)
        : context.push(Routes.article(articleId));

    final next = progress.nextIndex;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        if (path.description.isNotEmpty) Text(path.description, style: theme.textTheme.bodyLarge),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: LinearProgressIndicator(
                value: progress.fraction,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
                color: visual.color,
                backgroundColor: visual.color.withValues(alpha: 0.15),
              ),
            ),
            const SizedBox(width: 12),
            Text(l10n.pathProgress(progress.doneCount, progress.total),
                style: theme.textTheme.labelLarge),
          ],
        ),
        const SizedBox(height: 16),
        if (progress.complete)
          Card.filled(
            color: visual.color.withValues(alpha: 0.12),
            child: ListTile(
              leading: Icon(Icons.emoji_events, color: visual.color, size: 32),
              title: Text(l10n.pathCompleteTitle),
              subtitle: Text(l10n.pathCompleteBody),
            ),
          )
        else if (locked)
          FilledButton.icon(
            onPressed: () => openPremium(context, reason: PremiumReason.paths),
            icon: const Icon(Icons.workspace_premium),
            label: Text(l10n.pathUnlock),
          )
        else if (next != null)
          FilledButton.icon(
            onPressed: () => open(path.steps[next].articleId),
            icon: const Icon(Icons.play_arrow),
            label: Text(
              progress.started
                  ? l10n.pathContinue(byId[path.steps[next].articleId]?.title ?? '')
                  : l10n.pathStart,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        const SizedBox(height: 16),
        if (articles case AsyncError(:final error))
          Column(
            children: [
              Text(errorMessageFor(error, l10n), textAlign: TextAlign.center),
              TextButton(
                onPressed: () => ref.invalidate(pathArticlesProvider(path.id)),
                child: Text(l10n.retry),
              ),
            ],
          ),
        for (final (i, step) in path.steps.indexed)
          _StepTile(
            number: i + 1,
            title: byId[step.articleId]?.title,
            note: step.note,
            done: progress.done[i],
            isNext: i == next && !locked,
            color: visual.color,
            last: i == path.steps.length - 1,
            onTap: articles.hasValue && !byId.containsKey(step.articleId)
                ? null
                : () => open(step.articleId),
          ),
        if (path.quizId case final quizId?) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: locked
                ? () => openPremium(context, reason: PremiumReason.paths)
                : () => context.push(Routes.quiz(quizId)),
            icon: const Icon(Icons.quiz_outlined),
            label: Text(l10n.pathQuiz),
          ),
        ],
      ],
    );
  }
}

/// One numbered step on a vertical line; a tick once read.
class _StepTile extends StatelessWidget {
  const _StepTile({
    required this.number,
    required this.title,
    required this.note,
    required this.done,
    required this.isNext,
    required this.color,
    required this.last,
    required this.onTap,
  });

  final int number;
  final String? title;
  final String note;
  final bool done;
  final bool isNext;
  final Color color;
  final bool last;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Semantics(
      label: done ? l10n.pathStepDone : null,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 40,
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: done || isNext ? color : color.withValues(alpha: 0.15),
                      child: done
                          ? const Icon(Icons.check, size: 16, color: Colors.white)
                          : Text(
                              '$number',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: isNext ? Colors.white : color,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                    if (!last)
                      Expanded(
                        child: Container(width: 2, color: color.withValues(alpha: 0.25)),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(0, 12, 8, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      title == null
                          ? const Bone(width: 160, height: 16)
                          : Text(title!, style: theme.textTheme.titleMedium),
                      if (note.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          note,
                          style: theme.textTheme.bodyMedium
                              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                      ],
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
