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
    final articles = ref.watch(articlesInCategoryProvider(categoryId));
    return Scaffold(
      appBar: AppBar(title: Text(category?.title ?? '')),
      body: AsyncValueView(
        value: articles,
        onRetry: () => ref.invalidate(articlesInCategoryProvider(categoryId)),
        loading: () => const ListSkeleton(),
        data: (list) => list.isEmpty
            ? MessageView(
                icon: Icons.menu_book_outlined,
                message: context.l10n.categoryArticlesEmpty,
              )
            : ListView.separated(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: list.length,
                separatorBuilder: (_, _) =>
                    const Divider(indent: 82, height: 1),
                itemBuilder: (context, i) => ArticleTile(
                  title: list[i].title,
                  subtitle: list[i].summary,
                  categoryId: list[i].categoryId,
                  onTap: () => context.push(Routes.article(list[i].id)),
                ),
              ),
      ),
    );
  }
}
