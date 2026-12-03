import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/route_names.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../l10n/l10n.dart';
import '../../../encyclopedia/presentation/providers/encyclopedia_providers.dart';
import '../../../encyclopedia/presentation/widgets/category_visuals.dart';
import '../../domain/entities/quiz.dart';
import '../providers/quiz_providers.dart';

class QuizzesPage extends ConsumerWidget {
  const QuizzesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.quizzesTitle)),
      body: AsyncValueView(
        value: ref.watch(quizzesProvider),
        onRetry: () => ref.invalidate(quizzesProvider),
        data: (quizzes) => quizzes.isEmpty
            ? MessageView(icon: Icons.quiz_outlined, message: l10n.quizzesEmpty)
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: quizzes.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, i) => _QuizCard(quiz: quizzes[i]),
              ),
      ),
    );
  }
}

class _QuizCard extends ConsumerWidget {
  const _QuizCard({required this.quiz});

  final Quiz quiz;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final visual = CategoryVisual.of(
      quiz.categoryId == null ? null : ref.watch(categoryProvider(quiz.categoryId!)),
      theme.colorScheme,
    );
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(Routes.quiz(quiz.id)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: visual.color.withValues(alpha: 0.15),
                child: Icon(Icons.quiz, color: visual.color),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      quiz.title,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    if (quiz.description.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        quiz.description,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      context.l10n.quizQuestionCount(quiz.questions.length),
                      style: theme.textTheme.labelMedium
                          ?.copyWith(color: visual.color),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
