import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/error/failure_message.dart';
import '../../../../core/locale/content_language.dart';
import '../../../../core/routing/route_names.dart';
import '../../../../core/theme/appearance.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../../l10n/l10n.dart';
import '../../../bookmarks/presentation/widgets/bookmark_button.dart';
import '../../../progress/presentation/providers/activity_providers.dart';
import '../../../sharing/presentation/fact_card.dart';
import '../../domain/entities/article.dart';
import '../../domain/entities/reading_level.dart';
import '../providers/bilingual_providers.dart';
import '../providers/encyclopedia_providers.dart';
import '../providers/reading_providers.dart';
import '../providers/surprise_providers.dart';
import '../widgets/appearance_sheet.dart';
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
  final _partKeys = <String, GlobalKey>{};

  /// How far through the article the reader has scrolled, 0–1.
  final _progress = ValueNotifier<double>(0);

  /// Reading to (nearly) the end counts as finished, once per visit.
  bool _finished = false;

  GlobalKey _keyFor(_Anchor anchor) => _anchors.putIfAbsent(anchor, GlobalKey.new);
  GlobalKey _partKey(String partId) => _partKeys.putIfAbsent(partId, GlobalKey.new);

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    // Read-along: keep the passage being spoken in view.
    ref.listenManual(
      readAloudProvider(widget.articleId).select((s) => s.speaking ? s.partId : null),
      (_, partId) {
        final ctx = partId == null ? null : _partKeys[partId]?.currentContext;
        if (ctx == null) return;
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOutCubic,
          alignment: 0.15,
        );
      },
    );
    // Remember the article for "Continue reading" once it has loaded.
    ref.listenManual(articleProvider(widget.articleId), (_, next) {
      if (next.value case final article?) {
        ref.read(lastReadProvider.notifier).record(article);
      }
    }, fireImmediately: true);
  }

  bool _track(ScrollMetrics m, int depth) {
    if (depth == 0 && m.axis == Axis.vertical) {
      _progress.value = m.maxScrollExtent <= 0 ? 1 : (m.pixels / m.maxScrollExtent).clamp(0, 1);
      if (!_finished && _progress.value >= 0.9 && ref.read(articleProvider(widget.articleId)).hasValue) {
        _finished = true;
        // Notifications arrive during layout; record after it.
        Future.microtask(() => ref.read(activityProvider.notifier).finishArticle(widget.articleId));
      }
    }
    return false;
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
        bottom: loaded == null
            ? null
            : PreferredSize(
                preferredSize: const Size.fromHeight(3),
                child: ExcludeSemantics(
                  child: ValueListenableBuilder<double>(
                    valueListenable: _progress,
                    builder: (context, v, _) => LinearProgressIndicator(
                      value: v,
                      minHeight: 3,
                      backgroundColor: Colors.transparent,
                    ),
                  ),
                ),
              ),
        actions: [
          if (loaded != null) ...[
            _ReadAloudButton(article: loaded),
            IconButton(
              tooltip: context.l10n.appearanceTitle,
              icon: const Icon(Icons.text_fields),
              onPressed: () => showAppearanceSheet(context),
            ),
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
        loading: () => ArticleSkeleton(label: context.l10n.loadingArticle),
        data: (a) => NotificationListener<ScrollMetricsNotification>(
          onNotification: (n) => _track(n.metrics, n.depth),
          child: NotificationListener<ScrollUpdateNotification>(
            onNotification: (n) => _track(n.metrics, n.depth),
            child: ArticleTextScale(
              child: _ArticleBody(article: a, keyFor: _keyFor, partKey: _partKey),
            ),
          ),
        ),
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
    final speaking = ref.watch(readAloudProvider(article.id).select((s) => s.speaking));
    return IconButton(
      tooltip: speaking ? l10n.readAloudStop : l10n.readAloudStart,
      isSelected: speaking,
      icon: const Icon(Icons.volume_up_outlined),
      selectedIcon: const Icon(Icons.stop_circle_outlined),
      onPressed: () => ref.read(readAloudProvider(article.id).notifier).toggle(
            speechPartsFor(article, ref.read(readingLevelProvider)),
            language: ref.read(contentLanguageProvider),
          ),
    );
  }
}

class _ArticleBody extends ConsumerWidget {
  const _ArticleBody({required this.article, required this.keyFor, required this.partKey});

  final Article article;
  final GlobalKey Function(_Anchor) keyFor;
  final GlobalKey Function(String partId) partKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final category = ref.watch(categoryProvider(article.categoryId));
    final visual = CategoryVisual.of(category, theme.colorScheme);
    final level = ref.watch(readingLevelProvider);
    final muted = theme.textTheme.bodyMedium
        ?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final second = ref.watch(secondLanguageArticleProvider(article.id)).value;
    final secondTag = ref.watch(secondLanguageProvider).toUpperCase();
    List<Widget> alt(String first, String? other, {bool heading = false}) => [
          if (translationOf(first, other) case final text?)
            SecondLanguageText(text: text, tag: secondTag, heading: heading),
        ];
    String? secondSection(int i, String Function(ArticleSection) pick) =>
        second == null || i >= second.sections.length ? null : pick(second.sections[i]);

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
            child: _SpokenText(
              key: partKey(SpeechParts.title),
              articleId: article.id,
              partId: SpeechParts.title,
              text: article.title,
              style: theme.textTheme.headlineMedium,
            ),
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
          _SpokenText(
            key: partKey(SpeechParts.summary),
            articleId: article.id,
            partId: SpeechParts.summary,
            text: article.summaryFor(level),
            style: theme.textTheme.titleMedium?.copyWith(height: 1.45),
          ),
          ...alt(article.summaryFor(level), second?.summaryFor(level)),
          if (article.hero case final hero?) ...[
            const SizedBox(height: 20),
            LabelledIllustration(
              illustration: hero,
              visual: visual,
              heroTag: 'picture-${article.id}',
            ),
          ],
          for (final (i, section) in article.sections.indexed) ...[
            const SizedBox(height: 24),
            Row(
              key: keyFor(_SectionAnchor(i)),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: _SpokenText(
                      key: partKey(SpeechParts.heading(i)),
                      articleId: article.id,
                      partId: SpeechParts.heading(i),
                      text: section.heading,
                      style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l10n.readAlongListenFromHere,
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.play_circle_outline),
                  onPressed: () => ref.read(readAloudProvider(article.id).notifier).play(
                        speechPartsFor(article, level),
                        language: ref.read(contentLanguageProvider),
                        fromPartId: SpeechParts.heading(i),
                      ),
                ),
              ],
            ),
            ...alt(section.heading, secondSection(i, (s) => s.heading), heading: true),
            const SizedBox(height: 8),
            _SpokenText(
              key: partKey(SpeechParts.body(i)),
              articleId: article.id,
              partId: SpeechParts.body(i),
              text: section.bodyFor(level),
              glossary: article.glossary,
              style: theme.textTheme.bodyLarge,
            ),
            ...alt(section.bodyFor(level), secondSection(i, (s) => s.bodyFor(level))),
          ],
          if (article.keyFacts.isNotEmpty) ...[
            const SizedBox(height: 28),
            KeyFactsCard(
              key: keyFor(_FixedAnchor.keyFacts),
              facts: article.keyFacts,
              accent: visual.color,
              onShare: () => showFactShareSheet(context, article: article),
            ),
          ],
          if (article.relatedIds.isNotEmpty) ...[
            const SizedBox(height: 28),
            _KeepExploring(
              key: keyFor(_FixedAnchor.keepExploring),
              articleId: article.id,
            ),
          ],
          const SizedBox(height: 20),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.casino_outlined),
              label: Text(l10n.surpriseMe),
              onPressed: () => openSurprise(context, ref, currentId: article.id),
            ),
          ),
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
          if (article.creditLine case final credit?) ...[
            const SizedBox(height: 20),
            _CreditLine(credit: credit),
          ],
        ],
      ),
    );
  }
}

/// Text that highlights the word being read aloud (read-along). Only the
/// part being spoken rebuilds as words advance.
class _SpokenText extends ConsumerWidget {
  const _SpokenText({
    super.key,
    required this.articleId,
    required this.partId,
    required this.text,
    this.style,
    this.glossary = const [],
  });

  final String articleId;
  final String partId;
  final String text;
  final TextStyle? style;
  final List<GlossaryTerm> glossary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final highlight = ref.watch(readAloudProvider(articleId).select((s) => s.highlightIn(partId)));
    return GlossaryText(
      text: text,
      glossary: glossary,
      style: style,
      highlight: highlight,
      onTermTap: (term) => showGlossarySheet(context, term),
    );
  }
}

/// Opens a random published article (Surprise me).
Future<void> openSurprise(BuildContext context, WidgetRef ref, {String? currentId}) async {
  final messenger = ScaffoldMessenger.of(context);
  final router = GoRouter.of(context);
  final l10n = context.l10n;
  try {
    final id = await ref.read(surpriseMeProvider).pick(currentId: currentId);
    if (id == null) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.surpriseMeEmpty)));
      return;
    }
    unawaited(router.push(Routes.article(id)));
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(errorMessageFor(e, l10n))));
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

/// The licence credit for the text and pictures, e.g. "Text © 2026 …".
/// Tapping it opens About, where every content source is listed.
class _CreditLine extends StatelessWidget {
  const _CreditLine({required this.credit});

  final String credit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    return Semantics(
      button: true,
      label: context.l10n.articleCreditSemantics(credit),
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => context.push(Routes.about),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.copyright, size: 16, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  credit,
                  style: theme.textTheme.bodySmall?.copyWith(color: color),
                ),
              ),
            ],
          ),
        ),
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

/// The same paragraph in the second language, quieter and marked with its
/// language, under the first (side-by-side reading).
class SecondLanguageText extends StatelessWidget {
  const SecondLanguageText({super.key, required this.text, required this.tag, this.heading = false});

  final String text;

  /// "EN" or "VI".
  final String tag;
  final bool heading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: scheme.tertiary.withValues(alpha: 0.6), width: 3)),
        ),
        child: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Text.rich(
            TextSpan(children: [
              TextSpan(
                text: '$tag  ',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.tertiary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ),
              ),
              TextSpan(text: text),
            ]),
            style: (heading ? theme.textTheme.titleSmall : theme.textTheme.bodyMedium)
                ?.copyWith(color: scheme.onSurfaceVariant, height: 1.45),
          ),
        ),
      ),
    );
  }
}
