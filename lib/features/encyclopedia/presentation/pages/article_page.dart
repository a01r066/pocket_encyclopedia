import 'dart:async';

import 'package:flutter/foundation.dart' show ValueListenable, kIsWeb;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../field_guides/presentation/providers/field_guides_providers.dart';
import '../../../../core/error/failure_message.dart';
import '../../../../core/locale/content_language.dart';
import '../../../../core/routing/route_names.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/appearance.dart';
import '../../../../core/theme/contrast.dart';
import '../../../../core/widgets/responsive.dart';
import '../../../../core/web/page_meta.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../../../l10n/l10n.dart';
import '../../../bookmarks/presentation/widgets/bookmark_button.dart';
import '../../../history/presentation/providers/history_providers.dart';
import '../../../progress/presentation/providers/activity_providers.dart';
import '../../../usage/usage_reporter.dart';
import '../../../sharing/presentation/fact_card.dart';
import '../../domain/entities/article.dart';
import '../../domain/entities/reading_level.dart';
import '../providers/bilingual_providers.dart';
import '../providers/encyclopedia_providers.dart';
import '../providers/reading_providers.dart';
import '../providers/surprise_providers.dart';
import '../widgets/connections_section.dart';
import '../widgets/appearance_sheet.dart';
import '../widgets/article_block_view.dart';
import '../widgets/content_type_labels.dart';
import '../widgets/feedback_sheet.dart';
import '../widgets/article_preview_sheet.dart';
import '../widgets/category_visuals.dart';
import '../widgets/glossary_text.dart';
import '../widgets/key_facts_card.dart';
import '../widgets/labelled_illustration.dart';
import '../widgets/second_language_text.dart';

part 'article/article_actions.dart';
part 'article/article_badges.dart';
part 'article/article_body.dart';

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

/// One source in the list, the target of a numbered citation.
final class _SourceAnchor extends _Anchor {
  const _SourceAnchor(this.index);
  final int index;

  @override
  bool operator ==(Object other) => other is _SourceAnchor && other.index == index;
  @override
  int get hashCode => Object.hash('source', index);
}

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

  /// The Contents entry being read (highlighted in the side contents).
  final _active = ValueNotifier<_Anchor?>(null);

  final _scroll = ScrollController();

  /// Where the reader stopped last time, offered as "Continue reading"
  /// until they scroll or use it.
  final _resumeAt = ValueNotifier<double?>(null);

  late final DeviceHistoryNotifier _history = ref.read(deviceHistoryProvider.notifier);
  Article? _loaded;

  /// The position is only saved when the reader actually moved, so opening
  /// an article and backing out keeps the old position.
  bool _moved = false;

  GlobalKey _keyFor(_Anchor anchor) => _anchors.putIfAbsent(anchor, GlobalKey.new);
  GlobalKey _partKey(String partId) => _partKeys.putIfAbsent(partId, GlobalKey.new);

  @override
  void dispose() {
    if (_loaded case final article? when _moved) {
      // The notifier outlives this page; saving after dispose is fine.
      _history.record(article, _progress.value);
    }
    _progress.dispose();
    _active.dispose();
    _resumeAt.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    // Read-along: keep the passage being spoken in view.
    ref.listenManual(readAloudProvider(widget.articleId).select((s) => s.speaking ? s.partId : null), (_, partId) {
      final ctx = partId == null ? null : _partKeys[partId]?.currentContext;
      if (ctx == null) return;
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
        alignment: 0.15,
      );
    });
    // Remember the article for "Continue reading" once it has loaded.
    // When the article is already loaded (opened from a preview or a
    // carousel), this fires during initState, while the tree is building;
    // provider writes then wait for the microtask after it.
    ref.listenManual(articleProvider(widget.articleId), (_, next) {
      if (next.value case final article?) {
        final first = _loaded == null;
        _loaded = article;
        final prior = first ? ref.read(historyEntryProvider(article.id)) : null;
        if (prior != null && prior.resumable) _resumeAt.value = prior.progress;
        Future.microtask(() {
          if (!mounted) return;
          ref.read(lastReadProvider.notifier).record(article);
          if (first) {
            ref.read(usageReporterProvider).articleOpened(article.id);
            _history.record(article, prior?.progress ?? 0);
          }
        });
      }
    }, fireImmediately: true);
  }

  bool _track(ScrollMetrics m, int depth) {
    if (depth == 0 && m.axis == Axis.vertical) {
      _progress.value = m.maxScrollExtent <= 0 ? 1 : (m.pixels / m.maxScrollExtent).clamp(0, 1);
      if (m.pixels > 24) {
        _moved = true;
        _resumeAt.value = null;
      }
      if (!_finished && _progress.value >= 0.9 && ref.read(articleProvider(widget.articleId)).hasValue) {
        _finished = true;
        // Notifications arrive during layout; record after it.
        Future.microtask(() => ref.read(activityProvider.notifier).finishArticle(widget.articleId));
      }
      _updateActive();
    }
    return false;
  }

  /// The last Contents target whose top has scrolled past the app bar.
  void _updateActive() {
    _Anchor? current;
    final limit = MediaQuery.paddingOf(context).top + kToolbarHeight + 120;
    for (final entry in _anchors.entries) {
      final box = entry.value.currentContext?.findRenderObject();
      if (box is! RenderBox || !box.attached) continue;
      final top = box.localToGlobal(Offset.zero).dy;
      if (top <= limit) {
        final prevTop = current == null
            ? double.negativeInfinity
            : (_anchors[current]!.currentContext!.findRenderObject()! as RenderBox).localToGlobal(Offset.zero).dy;
        if (top >= prevTop) current = entry.key;
      }
    }
    if (_active.value != current) _active.value = current;
  }

  /// Browser tab title, description and canonical link (web reader only).
  void _describePage(Article a) {
    if (!kIsWeb) return;
    final lang = a.missingLanguage != null ? 'en' : ref.read(contentLanguageProvider);
    final site = context.l10n.appTitle;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || ModalRoute.of(context)?.isCurrent == false) return;
      setPageMeta(
        title: pageTitle(a.title, site),
        description: metaDescription(a.summary),
        path: articlePath(a.id, lang),
        lang: lang,
      );
    });
  }

  /// [watch] is false outside build (the contents sheet).
  List<(_Anchor, String)> _contentsEntries(Article article, {bool watch = true}) {
    final l10n = context.l10n;
    final related = watch
        ? ref.watch(relatedArticlesProvider(article.id))
        : ref.read(relatedArticlesProvider(article.id));
    return [
      for (final (i, s) in article.sections.indexed) (_SectionAnchor(i), s.heading),
      if (article.keyFacts.isNotEmpty) (_FixedAnchor.keyFacts, l10n.articleKeyFacts),
      if (related.value?.isNotEmpty ?? article.relatedIds.isNotEmpty)
        (_FixedAnchor.keepExploring, l10n.articleKeepExploring),
      if (article.sources.isNotEmpty) (_FixedAnchor.sources, l10n.articleSources),
    ];
  }

  void _scrollToKey(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: Motion.of(context, const Duration(milliseconds: 350)),
      curve: Curves.easeOutCubic,
      alignment: 0.3,
    );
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
    if (loaded != null) _describePage(loaded);
    final sideContents =
        loaded != null &&
        loaded.sections.length >= 2 &&
        MediaQuery.sizeOf(context).width >= Layout.articleSideTocBreakpoint;
    return Scaffold(
      appBar: AppBar(
        bottom: loaded == null
            ? null
            : PreferredSize(
                preferredSize: const Size.fromHeight(3),
                child: ExcludeSemantics(
                  child: ValueListenableBuilder<double>(
                    valueListenable: _progress,
                    builder: (context, v, _) =>
                        LinearProgressIndicator(value: v, minHeight: 3, backgroundColor: Colors.transparent),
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
            if (loaded.sections.length >= 2 && !sideContents)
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
              child: _WithResume(
                resumeAt: _resumeAt,
                onResume: _resume,
                child: sideContents
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _ArticleBody(
                              article: a,
                              keyFor: _keyFor,
                              partKey: _partKey,
                              controller: _scroll,
                              onCitation: _scrollToKey,
                            ),
                          ),
                          _SideContents(entries: _contentsEntries(a), active: _active, onTap: _scrollTo),
                        ],
                      )
                    : _ArticleBody(
                        article: a,
                        keyFor: _keyFor,
                        partKey: _partKey,
                        controller: _scroll,
                        onCitation: _scrollToKey,
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _resume() async {
    final at = _resumeAt.value;
    _resumeAt.value = null;
    if (at == null || !_scroll.hasClients) return;
    final target = at * _scroll.position.maxScrollExtent;
    final duration = Motion.of(context, const Duration(milliseconds: 500));
    if (duration == Duration.zero) {
      _scroll.jumpTo(target);
    } else {
      await _scroll.animateTo(target, duration: duration, curve: Curves.easeOutCubic);
    }
  }

  Future<void> _showContents(Article article) async {
    final l10n = context.l10n;
    final entries = _contentsEntries(article, watch: false);
    final picked = await showModalBottomSheet<_Anchor>(
      context: context,
      showDragHandle: true,
      // Grow to fit the list (up to 80% of the screen) instead of the
      // default half-height cap, so every entry is visible on most phones.
      isScrollControlled: true,
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.only(bottom: 12),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(l10n.articleContents, style: Theme.of(context).textTheme.titleMedium),
            ),
            for (final (anchor, label) in entries)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                leading: Icon(anchor is _SectionAnchor ? Icons.notes : Icons.bookmark_outline, size: 20),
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
