import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/model/display_language.dart';
import '../../../core/widgets/common.dart';
import '../data/quizzes_repository.dart';

class QuizzesPage extends ConsumerWidget {
  const QuizzesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quizzes = ref.watch(quizzesProvider);
    final lang = ref.watch(displayLanguageProvider);
    return PageFrame(
      title: 'Quizzes',
      subtitle: 'Question sets for the Quizzes tab and Question of the day.',
      actions: [FilledButton(onPressed: () => context.go(Paths.newQuiz), child: const Text('New quiz'))],
      child: AsyncBody(
        value: quizzes,
        data: (list) => list.isEmpty
            ? const Center(child: Text('No quizzes yet.'))
            : ListView(
                padding: const EdgeInsets.fromLTRB(40, 0, 40, 40),
                children: [
                  ListCard(
                    children: [
                      for (final q in list)
                        ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                          title: Text(q.title.shown(lang)),
                          subtitle: Text(
                            [
                              '${q.questions.length} question${q.questions.length == 1 ? '' : 's'}',
                              'order ${q.order}',
                              if (q.packageId != null) 'from ${q.packageId}',
                              'changed ${formatDateTime(q.updatedAt?.toDate())}',
                            ].join(' · '),
                          ),
                          trailing: StatusChip(q.status),
                          onTap: () => context.go(Paths.quiz(q.id)),
                        ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}
