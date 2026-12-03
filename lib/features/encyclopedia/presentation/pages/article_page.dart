import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/async_value_view.dart';
import '../../../../l10n/l10n.dart';
import '../../../bookmarks/presentation/widgets/bookmark_button.dart';
import '../../domain/entities/article.dart';
import '../../domain/entities/reading_level.dart';
import '../providers/encyclopedia_providers.dart';
import '../providers/reading_providers.dart';
import '../widgets/article_preview_sheet.dart';
import '../widgets/category_visuals.dart';
import '../widgets/glossary_text.dart';
import '../widgets/key_facts_card.dart';
import '../widgets/labelled_illustration.dart';

/// Scroll targets for the Contents sheet.
sealed class _Anchor {
  const _Anchor();
}

final class _SectionAnchor extends _Anchor {
  const _SectionAnchor(this.index);
  final int index;

  @override
  bool operator ==(Object other) => other is _SectionAnchor && other.index == index;
  @override
  int get hashCode => index.hashCode;
}

enum _FixedAnchor implements _Anchor { keyFacts, keepExploring, sources }

class ArticlePage extends ConsumerStatefulWidget {
  const ArticlePage({super.key, required this.articleId});

  final String articleId;

  @override
  ConsumerState<ArticlePage> createState() => _ArticlePageState();
}

class _ArticlePageState extends ConsumerState<ArticlePage> {
  final _anchors = <_Anchor, GlobalKey>{};

  GlobalKey _keyFor(_Anchor anchor) => _anchors.putIfAbsent(anchor, GlobalKey.new);

  @override
  void initState() {
    super.initState();
    // Remember the article for "Continue reading" once it has loaded.
    ref.listenManual(articleProvider(widget.articleId), (_, next) {
      if (next.value case final article?) {
        ref.read(lastReadProvider.notifier).record(article);
      }
    }, fireImmediately: true);
  }

  void _scrollTo(_Anchor anchor) {
    final ctx = _anchors[anchor]?.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
      alignment: 0.02,
    );
  }

  @override
  Widget build(BuildContext context) {
    final article = ref.watch(articleProvider(widget.articleId));
    final loaded = article.value;
    return Scaffold(
      appBar: AppBar(
        actions: [
          if (loaded != null) ...[
            _ReadAloudButton(article: loaded),
            if (loaded.sections.length >= 2)
              IconButton(
                tooltip: context.l10n.articleContents,
                icon: const Icon(Icons.toc),
                onPressed: () => _showContents(loaded),
              ),
            BookmarkButton(article: loaded),
          ],
        ],
      ),
      body: AsyncValueView(
        value: article,
        onRetry: () => ref.invalidate(articleProvider(widget.articleId)),
        data: (a) => _ArticleBody(article: a, keyFor: _keyFor),
      ),
    );
  }

  Future<void> _showContents(Article article) async {
    final l10n = context.l10n;
    final entries = <(_Anchor, String)>[
      for (final (i, s) in article.sections.indexed) (_SectionAnchor(i), s.heading),
      if (article.keyFacts.isNotEmpty) (_FixedAnchor.keyFacts, l10n.articleKeyFacts),
      if (article.relatedIds.isNotEmpty)
        (_FixedAnchor.keepExploring, l10n.articleKeepExploring),
      if (article.sources.isNotEmpty) (_FixedAnchor.sources, l10n.articleSources),
    ];
    final picked = await showModalBottomSheet<_Anchor>(
      context: context,
      showDragHandle: true,
      // Grow to fit the list (up to 80% of the screen) instead of the
      // default half-height cap, so every entry is visible on most phones.
      isScrollControlled: true,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.8,
      ),
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.only(bottom: 12),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(l10n.articleContents,
                  style: Theme.of(context).textTheme.titleMedium),
            ),
            for (final (anchor, label) in entries)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                leading: Icon(
                  anchor is _SectionAnchor ? Icons.notes : Icons.bookmark_outline,
                  size: 20,
                ),
                title: Text(label),
                onTap: () => Navigator.of(context).pop(anchor),
              ),
          ],
        ),
      ),
    );
    if (picked != null && mounted) {
      // Let the sheet finish closing before scrolling.
      await Future<void>.delayed(const Duration(milliseconds: 50));
      _scrollTo(picked);
    }
  }
}

class _ReadAloudButton extends ConsumerWidget {
  const _ReadAloudButton({required this.article});

  final Article article;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final speaking = ref.watch(readAloudProvider(article.id));
    return IconButton(
      tooltip: speaking ? l10n.readAloudStop : l10n.readAloudStart,
      isSelected: speaking,
      icon: const Icon(Icons.volume_up_outlined),
      selectedIcon: const Icon(Icons.stop_circle_outlined),
      onPressed: () => ref.read(readAloudProvider(article.id).notifier).toggle(
            speechPartsFor(article, ref.read(readingLevelProvider)),
          ),
    );
  }
}

class _ArticleBody extends ConsumerWidget {
  const _ArticleBody({required this.article, required this.keyFor});

  final Article article;
  final GlobalKey Function(_Anchor) keyFor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final category = ref.watch(categoryProvider(article.categoryId));
    final visual = CategoryVisual.of(category, theme.colorScheme);
    final level = ref.watch(readingLevelProvider);
    final muted = theme.textTheme.bodyMedium
        ?.copyWith(color: theme.colorScheme.onSurfaceVariant);

    // A plain Column (not a lazy list) so every Contents target exists.
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (category != null)
            Text(
              category.title.toUpperCase(),
              style: theme.textTheme.labelMedium?.copyWith(
                color: visual.color,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
              ),
            ),
          const SizedBox(height: 6),
          Semantics(
            header: true,
            child: Text(article.title, style: theme.textTheme.headlineMedium),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(l10n.articleReadingTime(article.readingMinutes), style: muted),
              _ReviewBadge(article: article),
            ],
          ),
          if (article.hasJuniorText) ...[
            const SizedBox(height: 14),
            const _ReadingLevelSwitch(),
          ],
          const SizedBox(height: 16),
          Text(
            article.summaryFor(level),
            style: theme.textTheme.titleMedium?.copyWith(height: 1.45),
          ),
          if (article.hero case final hero?) ...[
            const SizedBox(height: 20),
            LabelledIllustration(illustration: hero, visual: visual),
          ],
          for (final (i, section) in article.sections.indexed) ...[
            const SizedBox(height: 24),
            Semantics(
              key: keyFor(_SectionAnchor(i)),
              header: true,
              child: Text(
                section.heading,
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 8),
            GlossaryText(
              text: section.bodyFor(level),
              glossary: article.glossary,
              style: theme.textTheme.bodyLarge,
              onTermTap: (term) => showGlossarySheet(context, term),
            ),
          ],
          if (article.keyFacts.isNotEmpty) ...[
            const SizedBox(height: 28),
            KeyFactsCard(
              key: keyFor(_FixedAnchor.keyFacts),
              facts: article.keyFacts,
              accent: visual.color,
            ),
          ],
          if (article.relatedIds.isNotEmpty) ...[
            const SizedBox(height: 28),
            _KeepExploring(
              key: keyFor(_FixedAnchor.keepExploring),
              articleId: article.id,
            ),
          ],
          if (article.sources.isNotEmpty) ...[
            const SizedBox(height: 28),
            Text(
              l10n.articleSources,
              key: keyFor(_FixedAnchor.sources),
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 6),
            // Shown as text, not links: external links in a kids' app must sit
            // behind a parental gate (App Store Kids / Google Families).
            for (final source in article.sources)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: SelectableText(
                  source.url == null
                      ? source.title
                      : '${source.title} — ${Uri.tryParse(source.url!)?.host ?? source.url}',
                  style: muted,
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _ReadingLevelSwitch extends ConsumerWidget {
  const _ReadingLevelSwitch();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final level = ref.watch(readingLevelProvider);
    return Align(
      alignment: Alignment.centerLeft,
      child: SegmentedButton<ReadingLevel>(
        showSelectedIcon: false,
        segments: [
          ButtonSegment(
            value: ReadingLevel.junior,
            icon: const Icon(Icons.child_care, size: 18),
            label: Text(l10n.readingLevelJunior),
          ),
          ButtonSegment(
            value: ReadingLevel.standard,
            icon: const Icon(Icons.school_outlined, size: 18),
            label: Text(l10n.readingLevelStandard),
          ),
        ],
        selected: {level},
        onSelectionChanged: (s) =>
            ref.read(readingLevelProvider.notifier).set(s.first),
      ),
    );
  }
}

class _ReviewBadge extends StatelessWidget {
  const _ReviewBadge({required this.article});

  final Article article;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final reviewed = article.reviewedAt;
    final color =
        reviewed != null ? theme.colorScheme.primary : theme.colorScheme.outline;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          reviewed != null ? Icons.verified_outlined : Icons.pending_outlined,
          size: 16,
          color: color,
        ),
        const SizedBox(width: 4),
        Text(
          reviewed != null
              ? l10n.articleReviewedOn(reviewed)
              : l10n.articleNotReviewed,
          style: theme.textTheme.bodyMedium?.copyWith(color: color),
        ),
      ],
    );
  }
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
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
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
