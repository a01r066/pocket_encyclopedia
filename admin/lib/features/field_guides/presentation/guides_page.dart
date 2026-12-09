import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/model/display_language.dart';
import '../../../core/widgets/common.dart';
import '../data/guides_repository.dart';

class GuidesPage extends ConsumerWidget {
  const GuidesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final guides = ref.watch(guidesProvider);
    final lang = ref.watch(displayLanguageProvider);
    return PageFrame(
      title: 'Field guides',
      subtitle: 'Sets of articles readers download for offline reading. Free guides are open to '
          'everyone; the rest need Premium.',
      actions: [FilledButton(onPressed: () => context.go(Paths.newGuide), child: const Text('New guide'))],
      child: AsyncBody(
        value: guides,
        data: (list) => list.isEmpty
            ? const Center(child: Text('No field guides yet.'))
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
                              '${g.articleIds.length} article${g.articleIds.length == 1 ? '' : 's'}',
                              g.free ? 'free' : 'Premium',
                              'version ${g.version}',
                              'order ${g.order}',
                              'changed ${formatDateTime(g.updatedAt?.toDate())}',
                            ].join(' · '),
                          ),
                          trailing: StatusChip(g.status),
                          onTap: () => context.go(Paths.guide(g.id)),
                        ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}
