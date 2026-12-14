import '../../../../core/web/route_titles.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/error/failure_mapper.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/routing/route_names.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/responsive.dart';
import '../../../../l10n/l10n.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../encyclopedia/presentation/widgets/article_cards.dart';
import '../../../history/presentation/providers/history_providers.dart';
import '../../domain/article_collection.dart';
import '../providers/collections_providers.dart';
import '../widgets/collection_card.dart';

/// `/collections`: every published collection.
class CollectionsPage extends ConsumerWidget {
  const CollectionsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.collectionsTitle)),
      body: AsyncValueView(
        value: ref.watch(collectionsProvider),
        onRetry: () => ref.invalidate(collectionsProvider),
        data: (list) => list.isEmpty
            ? MessageView(
                icon: Icons.collections_bookmark_outlined,
                message: l10n.exploreSectionEmpty,
              )
            : CustomScrollView(
                slivers: [
                  SliverPageBody(
                    vertical: const EdgeInsets.symmetric(vertical: Space.lg),
                    sliver: SliverGrid.builder(
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 360,
                            mainAxisSpacing: Space.md,
                            crossAxisSpacing: Space.md,
                            mainAxisExtent: 300,
                          ),
                      itemCount: list.length,
                      itemBuilder: (context, i) => CollectionCard(
                        collection: list[i],
                        width: null,
                        onTap: () =>
                            context.push(Routes.collection(list[i].id)),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// `/collections/<id>`: the reading list in order, with each article's
/// progress, "Start" / "Continue" and Save.
class CollectionPage extends ConsumerWidget {
  const CollectionPage({super.key, required this.collectionId});

  final String collectionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final collection = ref.watch(collectionProvider(collectionId));
    final articles = ref.watch(collectionArticlesProvider(collectionId));
    return Scaffold(
      appBar: AppBar(actions: [_SaveButton(collectionId: collectionId)]),
      body: AsyncValueView<ArticleCollection?>(
        value: collection,
        onRetry: () => ref.invalidate(collectionsProvider),
        data: (c) {
          if (c == null) {
            return MessageView(
              icon: Icons.search_off,
              message: l10n.collectionNotFound,
            );
          }
          describePage(
            context,
            name: c.title,
            description: c.description,
            path: '/collections/$collectionId',
          );
          final list = articles.value ?? const [];
          final finishedIds = {
            for (final a in list)
              if (ref.watch(historyEntryProvider(a.id))?.finished ?? false)
                a.id,
          };
          final next = ArticleCollection.nextToRead([
            for (final a in list) a.id,
          ], finishedIds.contains);
          final started = list.any(
            (a) => ref.watch(historyEntryProvider(a.id)) != null,
          );
          return ListView(
            padding: const EdgeInsets.only(bottom: Space.x4),
            children: [
              PageBody(
                maxWidth: Layout.readingColumn,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(Radii.hero),
                      child: AspectRatio(
                        aspectRatio: 21 / 9,
                        child: CollectionCover(collection: c),
                      ),
                    ),
                    const SizedBox(height: Space.xl),
                    Text(
                      l10n.collectionKicker.toUpperCase(),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: context.palette.goldInk,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(height: Space.xs),
                    Semantics(
                      header: true,
                      child: Text(
                        c.title,
                        style: theme.textTheme.headlineMedium,
                      ),
                    ),
                    if (c.description.isNotEmpty) ...[
                      const SizedBox(height: Space.sm),
                      Text(
                        c.description,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: Space.lg),
                    Text(
                      l10n.collectionProgress(finishedIds.length, list.length),
                      style: theme.textTheme.labelLarge,
                    ),
                    const SizedBox(height: Space.sm),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: list.isEmpty
                            ? 0
                            : finishedIds.length / list.length,
                        minHeight: 6,
                        semanticsLabel: l10n.collectionProgress(
                          finishedIds.length,
                          list.length,
                        ),
                      ),
                    ),
                    if (next != null) ...[
                      const SizedBox(height: Space.lg),
                      FilledButton.icon(
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: Text(
                          started
                              ? l10n.collectionContinue
                              : l10n.collectionStart,
                        ),
                        onPressed: () => context.push(Routes.article(next)),
                      ),
                    ],
                    const SizedBox(height: Space.xxl),
                    if (articles.hasError)
                      MessageView(
                        icon: Icons.cloud_off_outlined,
                        message: errorMessageFor(articles.error!, l10n),
                        actionLabel: l10n.retry,
                        onAction: () => ref.invalidate(
                          collectionArticlesProvider(collectionId),
                        ),
                      )
                    else if (articles.isLoading)
                      const Center(child: CircularProgressIndicator())
                    else
                      Card(
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          children: [
                            for (final (i, a) in list.indexed) ...[
                              if (i > 0) const Divider(indent: 64),
                              ListTile(
                                leading: CircleAvatar(
                                  radius: 16,
                                  backgroundColor: finishedIds.contains(a.id)
                                      ? context.palette.success
                                      : theme.colorScheme.primaryContainer,
                                  foregroundColor: finishedIds.contains(a.id)
                                      ? Colors.white
                                      : theme.colorScheme.onPrimaryContainer,
                                  child: finishedIds.contains(a.id)
                                      ? Icon(
                                          Icons.check,
                                          size: 18,
                                          semanticLabel: l10n.historyFinished,
                                        )
                                      : Text('${i + 1}'),
                                ),
                                title: Text(a.title),
                                subtitle: Text(
                                  a.summary,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                trailing: SizedBox(
                                  width: 56,
                                  child: AspectRatio(
                                    aspectRatio: 1,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(
                                        Radii.input,
                                      ),
                                      child: ArticleArt(
                                        article: a,
                                        iconSize: 22,
                                      ),
                                    ),
                                  ),
                                ),
                                onTap: () => context.push(Routes.article(a.id)),
                              ),
                            ],
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Save / unsave for signed-in readers; guests are asked to sign in.
class _SaveButton extends ConsumerWidget {
  const _SaveButton({required this.collectionId});
  final String collectionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final saved = ref.watch(isCollectionSavedProvider(collectionId));
    final collection = ref.watch(collectionProvider(collectionId)).value;
    if (collection == null) return const SizedBox.shrink();
    return IconButton(
      tooltip: saved ? l10n.collectionUnsave : l10n.collectionSave,
      isSelected: saved,
      icon: const Icon(Icons.bookmark_add_outlined),
      selectedIcon: const Icon(Icons.bookmark_added),
      onPressed: () async {
        final uid = ref.read(currentUserProvider)?.uid;
        final messenger = ScaffoldMessenger.of(context);
        if (uid == null) {
          messenger.showSnackBar(
            SnackBar(
              content: Text(l10n.collectionSignInToSave),
              action: SnackBarAction(
                label: l10n.signIn,
                onPressed: () => context.push(Routes.login),
              ),
            ),
          );
          return;
        }
        final remote = ref.read(collectionsRemoteProvider);
        try {
          saved
              ? await remote.unsave(uid, collectionId)
              : await remote.save(uid, collection);
        } catch (e, st) {
          messenger.showSnackBar(
            SnackBar(content: Text(errorMessageFor(mapToFailure(e, st), l10n))),
          );
        }
      },
    );
  }
}
