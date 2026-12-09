import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/route_names.dart';
import '../../../../l10n/l10n.dart';
import '../../../encyclopedia/presentation/providers/encyclopedia_providers.dart';
import '../../../encyclopedia/presentation/widgets/category_visuals.dart';
import '../../../premium/presentation/widgets/premium_entry.dart';
import '../../domain/learning_path.dart';
import '../providers/paths_providers.dart';

/// "Learning paths" row on Explore; hidden until there are paths.
class PathsSection extends ConsumerWidget {
  const PathsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paths = ref.watch(pathsProvider).value ?? const [];
    if (paths.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.pathsTitle, style: theme.textTheme.titleLarge),
        Text(
          l10n.pathsSubtitle,
          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 150,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: paths.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (_, i) => PathCard(path: paths[i]),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class PathCard extends ConsumerWidget {
  const PathCard({super.key, required this.path});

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
    return SizedBox(
      width: 220,
      child: Card.outlined(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push(Routes.path(path.id)),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: visual.color.withValues(alpha: 0.15),
                      child: Icon(
                        progress.complete ? Icons.emoji_events : visual.icon,
                        size: 18,
                        color: visual.color,
                      ),
                    ),
                    const Spacer(),
                    if (locked) const PremiumBadge(),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  path.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall,
                ),
                const Spacer(),
                LinearProgressIndicator(
                  value: progress.fraction,
                  borderRadius: BorderRadius.circular(4),
                  color: visual.color,
                  backgroundColor: visual.color.withValues(alpha: 0.15),
                ),
                const SizedBox(height: 6),
                Text(
                  progress.complete
                      ? l10n.pathComplete
                      : l10n.pathProgress(progress.doneCount, progress.total),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
