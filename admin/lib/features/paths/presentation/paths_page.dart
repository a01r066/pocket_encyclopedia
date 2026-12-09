import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/model/display_language.dart';
import '../../../core/widgets/common.dart';
import '../data/paths_repository.dart';

class PathsPage extends ConsumerWidget {
  const PathsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final guides = ref.watch(pathsProvider);
    final lang = ref.watch(displayLanguageProvider);
    return PageFrame(
      title: 'Learning paths',
      subtitle: 'Short trails of articles with progress for each reader. Free paths are open to '
          'everyone; the rest need Premium.',
      actions: [FilledButton(onPressed: () => context.go(Paths.newPath), child: const Text('New path'))],
      child: AsyncBody(
        value: guides,
        data: (list) => list.isEmpty
            ? const Center(child: Text('No learning paths yet.'))
            : ListView(
                padding: const EdgeInsets.fromLTRB(40, 0, 40, 40),
                children: [
                  ListCard(
                    children: [
                      for (final g in list)
                        ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                          leading: Icon(g.free ? Icons.lock_open : Icons.workspace_premium_outlined),
                          title: Text(g.title.shown(lang)),
                          subtitle: Text(
                            [
                              '${g.steps.length} step${g.steps.length == 1 ? '' : 's'}',
                              g.free ? 'free' : 'Premium',
                              if (g.quizId != null) 'quiz ${g.quizId}',
                              'order ${g.order}',
                              'changed ${formatDateTime(g.updatedAt?.toDate())}',
                            ].join(' · '),
                          ),
                          trailing: StatusChip(g.status),
                          onTap: () => context.go(Paths.path(g.id)),
                        ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}
