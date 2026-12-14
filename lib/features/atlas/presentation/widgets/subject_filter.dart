import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/l10n.dart';
import '../../../encyclopedia/domain/entities/article.dart';
import '../../../encyclopedia/domain/entities/category.dart';
import '../../../encyclopedia/presentation/providers/encyclopedia_providers.dart';
import '../providers/atlas_providers.dart';

/// "All subjects" plus one chip per top-level subject that [articles] use.
/// Hidden when they all share one subject.
class SubjectFilter extends ConsumerWidget {
  const SubjectFilter({super.key, required this.articles});
  final List<Article> articles;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tree = ref.watch(categoriesProvider).value ?? const <Category>[];
    final chosen = ref.watch(atlasSubjectProvider);
    final used = {for (final a in articles) tree.rootOf(a.categoryId)};
    final subjects = [
      for (final c in tree.topLevel)
        if (used.contains(c.id)) c,
    ];
    if (subjects.length < 2) return const SizedBox.shrink();
    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          ChoiceChip(
            label: Text(context.l10n.searchAllSubjects),
            selected: chosen == null,
            onSelected: (_) => ref.read(atlasSubjectProvider.notifier).state = null,
          ),
          for (final c in subjects)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: ChoiceChip(
                label: Text(c.title),
                selected: chosen == c.id,
                onSelected: (_) => ref.read(atlasSubjectProvider.notifier).state = c.id,
              ),
            ),
        ],
      ),
    );
  }
}
