import '../../../../core/web/route_titles.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/route_names.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../../l10n/l10n.dart';
import '../providers/encyclopedia_providers.dart';
import '../widgets/article_tile.dart';

class CategoryPage extends ConsumerWidget {
  const CategoryPage({super.key, required this.categoryId});

  final String categoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final category = ref.watch(categoryProvider(categoryId));
    final parent = category?.parentId == null ? null : ref.watch(categoryProvider(category!.parentId!));
    final children = ref.watch(subCategoriesProvider(categoryId));
    final articles = ref.watch(articlesInCategoryProvider(categoryId));
    final l10n = context.l10n;
    // Sub-subjects to jump to, and the way back up from one.
    final header = [
      if (category != null && category.description.trim().isNotEmpty)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Text(
            category.description,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ),
      if (parent != null)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => context.go(Routes.category(parent.id)),
              icon: const Icon(Icons.arrow_upward, size: 18),
              label: Text(l10n.categoryPartOf(parent.title)),
            ),
          ),
        ),
      if (children.isNotEmpty)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in children)
                ActionChip(
                  avatar: const Icon(Icons.subdirectory_arrow_right, size: 18),
                  label: Text(c.title),
                  onPressed: () => context.go(Routes.category(c.id)),
                ),
            ],
          ),
        ),
    ];
    if (category != null) {
      describePage(
        context,
        name: category.title,
        description: category.description,
        path: '/explore/category/$categoryId',
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(category?.title ?? '')),
      body: AsyncValueView(
        value: articles,
        onRetry: () => ref.invalidate(articlesInCategoryProvider(categoryId)),
        loading: () => const ListSkeleton(),
        data: (list) => list.isEmpty && header.isEmpty
            ? MessageView(
                icon: Icons.menu_book_outlined,
                message: l10n.categoryArticlesEmpty,
              )
            : ListView(
                padding: const EdgeInsets.only(bottom: 8),
                children: [
                  ...header,
                  if (list.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(l10n.categoryArticlesEmpty),
                    ),
                  for (final (i, a) in list.indexed) ...[
                    if (i > 0) const Divider(indent: 82, height: 1),
                    ArticleTile(
                      title: a.title,
                      subtitle: a.summary,
                      categoryId: a.categoryId,
                      onTap: () => context.push(Routes.article(a.id)),
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}
