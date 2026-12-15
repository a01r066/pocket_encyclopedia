part of '../article_page.dart';

/// Contents beside the text on wide screens; the entry being read is
/// highlighted.
class _SideContents extends StatelessWidget {
  const _SideContents({required this.entries, required this.active, required this.onTap});

  final List<(_Anchor, String)> entries;
  final ValueListenable<_Anchor?> active;
  final void Function(_Anchor) onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;
    return SizedBox(
      width: 264,
      // Keep this list's scrolling out of the article's progress tracking.
      child: NotificationListener<Notification>(
        onNotification: (n) => n is ScrollNotification || n is ScrollMetricsNotification,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(Space.sm, Space.xxl, Space.xl, Space.xxl),
          child: ValueListenableBuilder<_Anchor?>(
            valueListenable: active,
            builder: (context, current, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: Space.md, bottom: Space.sm),
                  child: Text(
                    context.l10n.articleContents,
                    style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ),
                for (final (anchor, label) in entries)
                  Semantics(
                    selected: anchor == current,
                    button: true,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(Radii.input),
                      onTap: () => onTap(anchor),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.sm),
                        decoration: BoxDecoration(
                          border: Border(
                            left: BorderSide(width: 3, color: anchor == current ? palette.gold : palette.border),
                          ),
                        ),
                        child: Text(
                          label,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: anchor == current ? theme.colorScheme.onSurface : theme.colorScheme.onSurfaceVariant,
                            fontWeight: anchor == current ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ReadAloudButton extends ConsumerWidget {
  const _ReadAloudButton({required this.article});

  final Article article;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final speaking = ref.watch(readAloudProvider(article.id).select((s) => s.speaking));
    return IconButton(
      tooltip: speaking ? l10n.readAloudStop : l10n.readAloudStart,
      isSelected: speaking,
      icon: const Icon(Icons.volume_up_outlined),
      selectedIcon: const Icon(Icons.stop_circle_outlined),
      onPressed: () => ref
          .read(readAloudProvider(article.id).notifier)
          .toggle(speechPartsFor(article, ref.read(readingLevelProvider)), language: ref.read(contentLanguageProvider)),
    );
  }
}

/// "Continue reading" pill over the article while [resumeAt] is set.
class _WithResume extends StatelessWidget {
  const _WithResume({required this.resumeAt, required this.onResume, required this.child});

  final ValueListenable<double?> resumeAt;
  final VoidCallback onResume;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      child,
      ValueListenableBuilder<double?>(
        valueListenable: resumeAt,
        builder: (context, at, _) => at == null
            ? const SizedBox.shrink()
            : Positioned(
                left: 0,
                right: 0,
                bottom: Space.xl + MediaQuery.paddingOf(context).bottom,
                child: Center(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: Space.xl, vertical: Space.md),
                    ),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(context.l10n.historyContinueAt((at * 100).round())),
                    onPressed: onResume,
                  ),
                ),
              ),
      ),
    ],
  );
}

class _KeepExploring extends ConsumerWidget {
  const _KeepExploring({super.key, required this.articleId});

  final String articleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final related = ref.watch(relatedArticlesProvider(articleId)).value;
    if (related == null || related.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.articleKeepExploring,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final r in related)
              ActionChip(
                avatar: const Icon(Icons.visibility_outlined, size: 18),
                label: Text(r.title),
                onPressed: () => showArticlePreview(context, r),
              ),
          ],
        ),
      ],
    );
  }
}

/// Saves this one article (and its picture) on the device for reading
/// offline, or removes it. Not on the web.
class _OfflineButton extends ConsumerWidget {
  const _OfflineButton({required this.articleId});
  final String articleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final saved = ref.watch(offlineArticleIdsProvider).contains(articleId);
    final busy = ref.watch(guideDownloadsProvider.select((s) => s.progress.containsKey(offlineArticlesGuideId)));
    final notifier = ref.read(guideDownloadsProvider.notifier);
    final button = TextButton.icon(
      style: TextButton.styleFrom(visualDensity: VisualDensity.standard),
      icon: Icon(saved ? Icons.offline_pin : Icons.download_for_offline_outlined, size: 20),
      label: Text(busy ? l10n.offlineSaving : (saved ? l10n.offlineSaved : l10n.offlineSave)),
      onPressed: busy
          ? null
          : () async {
              final messenger = ScaffoldMessenger.of(context);
              if (saved) {
                await notifier.removeArticle(articleId);
                return;
              }
              if (ref.read(offlineArticleIdsProvider).length >= maxOfflineArticles) {
                messenger.showSnackBar(SnackBar(content: Text(l10n.offlineFull(maxOfflineArticles))));
                return;
              }
              if (!await notifier.saveArticle(articleId)) {
                messenger.showSnackBar(SnackBar(content: Text(l10n.offlineFailed)));
              }
            },
    );
    return Tooltip(message: saved ? l10n.offlineRemove : l10n.offlineSave, child: button);
  }
}
