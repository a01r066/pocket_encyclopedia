import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/route_names.dart';
import '../../../../l10n/l10n.dart';
import '../../../encyclopedia/domain/entities/reading_level.dart';
import '../../../encyclopedia/presentation/providers/reading_providers.dart';
import '../../domain/answer.dart';

/// A short answer at the top of Search, in the reader's level, with the
/// article that explains it.
class AnswerCard extends ConsumerWidget {
  const AnswerCard({super.key, required this.answer, this.onOpen});

  final Answer answer;

  /// Called before opening the article (Search remembers the query).
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final junior = ref.watch(readingLevelProvider) == ReadingLevel.junior;
    final text = junior ? answer.juniorAnswer ?? answer.answer : answer.answer;
    return Card.filled(
      color: scheme.secondaryContainer,
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.tips_and_updates_outlined, size: 18, color: scheme.onSecondaryContainer),
                const SizedBox(width: 6),
                Text(
                  l10n.answerLabel,
                  style: theme.textTheme.labelLarge?.copyWith(color: scheme.onSecondaryContainer),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              answer.question,
              style: theme.textTheme.titleMedium?.copyWith(
                color: scheme.onSecondaryContainer,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              text,
              style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onSecondaryContainer),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () {
                  onOpen?.call();
                  context.push(Routes.article(answer.articleId));
                },
                icon: const Icon(Icons.arrow_forward),
                label: Text(l10n.answerReadMore),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
