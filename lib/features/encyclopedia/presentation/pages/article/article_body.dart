part of '../article_page.dart';

class _ArticleBody extends ConsumerWidget {
  const _ArticleBody({
    required this.article,
    required this.keyFor,
    required this.partKey,
    required this.controller,
    required this.onCitation,
  });

  final ScrollController controller;

  /// Scrolls to a source row (from a numbered citation).
  final ValueChanged<GlobalKey> onCitation;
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
    final muted = theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final second = ref.watch(secondLanguageArticleProvider(article.id)).value;
    final secondTag = ref.watch(secondLanguageProvider).toUpperCase();
    List<Widget> alt(String first, String? other, {bool heading = false}) => [
      if (translationOf(first, other) case final text?)
        SecondLanguageText(text: text, tag: secondTag, heading: heading),
    ];
    String? secondSection(int i, String Function(ArticleSection) pick) =>
        second == null || i >= second.sections.length ? null : pick(second.sections[i]);

    // A plain Column (not a lazy list) so every Contents target exists.
    // On wide screens the text keeps a comfortable reading measure.
    return SingleChildScrollView(
      controller: controller,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
      child: PageBody(
        maxWidth: Layout.readingColumn,
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (article.contentType != ContentType.article) ...[
                  _TypeBadge(type: article.contentType),
                  const SizedBox(width: 10),
                ],
                if (category != null)
                  Flexible(
                    child: Text(
                      category.title.toUpperCase(),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: readableOn(visual.color, theme.scaffoldBackgroundColor),
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
              ],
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
            if (article.subtitle case final subtitle?) ...[
              const SizedBox(height: 4),
              Text(subtitle, style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            ],
            if (article.when != null || article.place != null) ...[
              const SizedBox(height: 8),
              _WhenWhere(article: article),
            ],
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(l10n.articleReadingTime(article.readingMinutes), style: muted),
                _ReviewBadge(article: article),
                if (canSaveGuides) _OfflineButton(articleId: article.id),
              ],
            ),
            if (article.missingLanguage case final lang?) ...[
              const SizedBox(height: 12),
              _MissingLanguageNote(language: lang),
            ],
            if (article.hasJuniorText) ...[const SizedBox(height: 14), const _ReadingLevelSwitch()],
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
              // A picture, not a wall: capped so the text stays in view
              // on tablets and in wide browsers.
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: LabelledIllustration(illustration: hero, visual: visual, heroTag: 'picture-${article.id}'),
                ),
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
                    icon: const Icon(Icons.play_circle_outline),
                    onPressed: () => ref
                        .read(readAloudProvider(article.id).notifier)
                        .play(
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
                citations: section.citationsFor(level),
                onCitationTap: (source) => onCitation(keyFor(_SourceAnchor(source))),
              ),
              ...alt(section.bodyFor(level), secondSection(i, (s) => s.bodyFor(level))),
              for (final block in section.blocks) ArticleBlockView(block: block, accent: visual.color),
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
            const SizedBox(height: 28),
            ConnectionsSection(articleId: article.id),
            ...[
              const SizedBox(height: 28),
              _KeepExploring(key: keyFor(_FixedAnchor.keepExploring), articleId: article.id),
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
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                icon: const Icon(Icons.flag_outlined),
                label: Text(l10n.feedbackReport),
                onPressed: () => showFeedbackSheet(context, article),
              ),
            ),
            if (article.sources.isNotEmpty) ...[
              const SizedBox(height: 28),
              Text(l10n.articleSources, key: keyFor(_FixedAnchor.sources), style: theme.textTheme.titleSmall),
              const SizedBox(height: 6),
              // Shown as text, not links: external links in a kids' app must sit
              // behind a parental gate (App Store Kids / Google Families).
              for (final (i, source) in article.sources.indexed)
                Padding(
                  key: keyFor(_SourceAnchor(i)),
                  padding: const EdgeInsets.only(bottom: 4),
                  child: SelectableText(
                    '${i + 1}. ${source.url == null ? source.title : '${source.title} — ${Uri.tryParse(source.url!)?.host ?? source.url}'}',
                    style: muted,
                  ),
                ),
            ],
            if (article.creditLine case final credit?) ...[const SizedBox(height: 20), _CreditLine(credit: credit)],
          ],
        ),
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
    this.citations = const [],
    this.onCitationTap,
  });

  final String articleId;
  final String partId;
  final String text;
  final TextStyle? style;
  final List<GlossaryTerm> glossary;
  final List<Citation> citations;
  final ValueChanged<int>? onCitationTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final highlight = ref.watch(readAloudProvider(articleId).select((s) => s.highlightIn(partId)));
    return GlossaryText(
      text: text,
      glossary: glossary,
      style: style,
      highlight: highlight,
      citations: citations,
      onCitationTap: onCitationTap,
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
        onSelectionChanged: (s) => ref.read(readingLevelProvider.notifier).set(s.first),
      ),
    );
  }
}
