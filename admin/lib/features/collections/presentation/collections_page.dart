import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/model/display_language.dart';
import '../../../core/widgets/common.dart';
import '../data/collections_repository.dart';

class CollectionsPage extends ConsumerWidget {
  const CollectionsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collections = ref.watch(collectionsProvider);
    final lang = ref.watch(displayLanguageProvider);
    return PageFrame(
      title: 'Collections',
      subtitle: 'Curated reading lists on a theme, shown on Explore. Readers can save them and '
          'read them in order.',
      actions: [FilledButton(onPressed: () => context.go(Paths.newCollection), child: const Text('New collection'))],
      child: AsyncBody(
        value: collections,
        data: (list) => list.isEmpty
            ? const Center(child: Text('No collections yet.'))
            : ListView(
                padding: const EdgeInsets.fromLTRB(40, 0, 40, 40),
                children: [
                  ListCard(
                    children: [
                      for (final g in list)
                        ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                          leading: const Icon(Icons.collections_bookmark_outlined),
                          title: Text(g.title.shown(lang)),
                          subtitle: Text(
                            [
                              '${g.articleIds.length} article${g.articleIds.length == 1 ? '' : 's'}',
                              'order ${g.order}',
                              'changed ${formatDateTime(g.updatedAt?.toDate())}',
                            ].join(' · '),
                          ),
                          trailing: StatusChip(g.status),
                          onTap: () => context.go(Paths.collection(g.id)),
                        ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}
