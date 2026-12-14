import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/route_names.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../l10n/l10n.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/responsive.dart';
import '../../../collections/presentation/providers/collections_providers.dart';
import '../../../encyclopedia/presentation/widgets/article_tile.dart';
import '../../../field_guides/presentation/providers/field_guides_providers.dart';
import '../../../history/presentation/widgets/history_list.dart';
import '../../domain/entities/bookmark.dart';
import '../providers/bookmarks_providers.dart';

/// Saved tab: articles and collections saved to the account, and the
/// reading history (which works without an account too).
class BookmarksPage extends ConsumerWidget {
  const BookmarksPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return DefaultTabController(
      length: canSaveGuides ? 4 : 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.savedTitle),
          bottom: TabBar(
            // Four labels do not fit a phone, and Vietnamese labels are longer
            // still: scroll instead of clipping them.
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: l10n.savedArticlesTab),
              Tab(text: l10n.collectionsTitle),
              Tab(text: l10n.historyTitle),
              if (canSaveGuides) Tab(text: l10n.offlineTitle),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _SavedArticles(),
            _SavedCollections(),
            HistoryList(),
            if (canSaveGuides) _OfflineArticles(),
          ],
        ),
      ),
    );
  }
}

/// Single articles saved for reading offline (no account needed).
class _OfflineArticles extends ConsumerWidget {
  const _OfflineArticles();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AsyncValueView(
      value: ref.watch(offlineArticlesProvider),
      onRetry: () => ref.invalidate(offlineArticlesProvider),
      data: (articles) => articles.isEmpty
          ? MessageView(icon: Icons.download_for_offline_outlined, title: l10n.offlineTitle, message: l10n.offlineHint)
          : ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: Text(l10n.offlineHint, style: Theme.of(context).textTheme.bodyMedium),
                ),
                for (final a in articles)
                  PageBody(
                    maxWidth: Layout.formColumn,
                    padding: EdgeInsets.zero,
                    child: Row(
                      children: [
                        Expanded(
                          child: ArticleTile(
                            title: a.title,
                            subtitle: a.summary,
                            categoryId: a.categoryId,
                            onTap: () => context.push(Routes.article(a.id)),
                          ),
                        ),
                        IconButton(
                          tooltip: l10n.offlineRemove,
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => ref.read(guideDownloadsProvider.notifier).removeArticle(a.id),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}

class _SignInPrompt extends StatelessWidget {
  const _SignInPrompt();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MessageView(
      icon: Icons.bookmarks_outlined,
      title: l10n.savedSignedOutTitle,
      message: l10n.savedSignedOutBody,
      actionLabel: l10n.signIn,
      onAction: () => context.push(Routes.login),
    );
  }
}

class _SavedArticles extends ConsumerWidget {
  const _SavedArticles();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    if (ref.watch(currentUserProvider) == null) return const _SignInPrompt();
    return AsyncValueView(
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
            ? MessageView(icon: Icons.bookmark_add_outlined, message: l10n.savedEmpty)
            : ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: bookmarks.length,
                itemBuilder: (context, i) => PageBody(
                  maxWidth: Layout.formColumn,
                  padding: EdgeInsets.zero,
                  child: _BookmarkRow(bookmark: bookmarks[i]),
                ),
              );
      },
    );
  }
}

class _SavedCollections extends ConsumerWidget {
  const _SavedCollections();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    if (ref.watch(currentUserProvider) == null) return const _SignInPrompt();
    return AsyncValueView(
      value: ref.watch(savedCollectionsProvider),
      onRetry: () => ref.invalidate(savedCollectionsProvider),
      data: (list) => list.isEmpty
          ? MessageView(
              icon: Icons.collections_bookmark_outlined,
              message: l10n.savedCollectionsEmpty,
              actionLabel: l10n.collectionsBrowse,
              onAction: () => context.push(Routes.collections),
            )
          : ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                for (final c in list)
                  PageBody(
                    maxWidth: Layout.formColumn,
                    padding: EdgeInsets.zero,
                    child: ListTile(
                      leading: const Icon(Icons.collections_bookmark_outlined),
                      title: Text(c.title),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push(Routes.collection(c.collectionId)),
                    ),
                  ),
              ],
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
