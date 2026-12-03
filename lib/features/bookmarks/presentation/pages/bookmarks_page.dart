import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/route_names.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../l10n/l10n.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../encyclopedia/presentation/widgets/article_tile.dart';
import '../../domain/entities/bookmark.dart';
import '../providers/bookmarks_providers.dart';

class BookmarksPage extends ConsumerWidget {
  const BookmarksPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final signedIn = ref.watch(currentUserProvider) != null;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.savedTitle)),
      body: !signedIn
          ? MessageView(
              icon: Icons.bookmarks_outlined,
              title: l10n.savedSignedOutTitle,
              message: l10n.savedSignedOutBody,
              actionLabel: l10n.signIn,
              onAction: () => context.push(Routes.login),
            )
          : AsyncValueView(
              value: ref.watch(bookmarksProvider),
              onRetry: () => ref.invalidate(bookmarksProvider),
              data: (all) {
                // Apply optimistic removals so a swiped row leaves the tree
                // in the same frame (Dismissible requires it).
                final ids = ref.watch(bookmarkedIdsProvider);
                final bookmarks = [
                  for (final b in all)
                    if (ids.contains(b.articleId)) b,
                ];
                return bookmarks.isEmpty
                    ? MessageView(
                        icon: Icons.bookmark_add_outlined,
                        message: l10n.savedEmpty,
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: bookmarks.length,
                        itemBuilder: (context, i) =>
                            _BookmarkRow(bookmark: bookmarks[i]),
                      );
              },
            ),
    );
  }
}

class _BookmarkRow extends ConsumerWidget {
  const _BookmarkRow({required this.bookmark});

  final Bookmark bookmark;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return Dismissible(
      key: ValueKey(bookmark.articleId),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        color: scheme.errorContainer,
        child: Icon(Icons.bookmark_remove, color: scheme.onErrorContainer),
      ),
      onDismissed: (_) {
        final notifier = ref.read(bookmarkToggleProvider.notifier);
        notifier.toggle(bookmark, currentlySaved: true);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(l10n.savedRemoved),
              action: SnackBarAction(
                label: l10n.undo,
                onPressed: () => notifier.toggle(bookmark, currentlySaved: false),
              ),
            ),
          );
      },
      child: ArticleTile(
        title: bookmark.title,
        categoryId: bookmark.categoryId,
        onTap: () => context.push(Routes.article(bookmark.articleId)),
      ),
    );
  }
}
