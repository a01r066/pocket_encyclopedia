import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/model/display_language.dart';
import '../../../core/widgets/common.dart';
import '../data/answers_repository.dart';

class AnswersPage extends ConsumerWidget {
  const AnswersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final guides = ref.watch(answersProvider);
    final lang = ref.watch(displayLanguageProvider);
    return PageFrame(
      title: 'Answers',
      subtitle: 'Short answers shown at the top of Search when a reader asks a question.',
      actions: [FilledButton(onPressed: () => context.go(Paths.newAnswer), child: const Text('New answer'))],
      child: AsyncBody(
        value: guides,
        data: (list) => list.isEmpty
            ? const Center(child: Text('No answers yet.'))
            : ListView(
                padding: const EdgeInsets.fromLTRB(40, 0, 40, 40),
                children: [
                  ListCard(
                    children: [
                      for (final g in list)
                        ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                          leading: const Icon(Icons.tips_and_updates_outlined),
                          title: Text(g.question.shown(lang)),
                          subtitle: Text(
                            [
                              'article ${g.articleId ?? '–'}',
                              if (g.answer.missingVi) 'needs Vietnamese',
                              'changed ${formatDateTime(g.updatedAt?.toDate())}',
                            ].join(' · '),
                          ),
                          trailing: StatusChip(g.status),
                          onTap: () => context.go(Paths.answer(g.id)),
                        ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}
