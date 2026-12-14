import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/error/failure_message.dart';
import '../../../../core/routing/route_names.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../l10n/l10n.dart';
import '../../../answers/domain/answer.dart';
import '../../../answers/presentation/providers/answers_providers.dart';
import '../../../answers/presentation/widgets/answer_card.dart';
import '../../../encyclopedia/domain/entities/category.dart';
import '../../../encyclopedia/domain/entities/article.dart';
import '../../../encyclopedia/presentation/providers/encyclopedia_providers.dart';
import '../../../encyclopedia/presentation/widgets/article_block_view.dart' show contentTypeIcon;
import '../../../encyclopedia/presentation/widgets/article_tile.dart';
import '../../../encyclopedia/presentation/widgets/content_type_labels.dart';
import '../providers/search_providers.dart';

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  late final TextEditingController _controller =
      TextEditingController(text: ref.read(searchTextProvider));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _setQuery(String text) {
    if (_controller.text != text) {
      _controller.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    }
    ref.read(searchTextProvider.notifier).state = text;
    ref.read(searchCategoryProvider.notifier).state = null;
    ref.read(searchTypeProvider.notifier).state = null;
    ref.read(searchVisibleProvider.notifier).state = searchPageSize;
  }

  void _remember() =>
      ref.read(recentSearchesProvider.notifier).add(_controller.text);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final results = ref.watch(searchResultsProvider);
    final answer = ref.watch(searchAnswerProvider).value;
    final text = ref.watch(searchTextProvider);

    // Session cleanup can clear the query from outside this widget.
    ref.listen(searchTextProvider, (_, next) {
      if (next.isEmpty && _controller.text.isNotEmpty) _controller.clear();
    });

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        title: TextField(
          controller: _controller,
          onChanged: _setQuery,
          onSubmitted: (_) => _remember(),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: l10n.searchHint,
            prefixIcon: const Icon(Icons.search),
            suffixIcon: text.isEmpty
                ? null
                : IconButton(
                    tooltip: l10n.searchClear,
                    icon: const Icon(Icons.close),
                    onPressed: () => _setQuery(''),
                  ),
          ),
        ),
      ),
      body: Column(
        children: [
          if (results.isLoading)
            const LinearProgressIndicator(minHeight: 2)
          else
            const SizedBox(height: 2),
          Expanded(
            child: switch (results) {
              AsyncError(:final error) => MessageView(
                  icon: Icons.cloud_off_outlined,
                  message: errorMessageFor(error, l10n),
                  actionLabel: l10n.retry,
                  onAction: () => ref.invalidate(searchResultsProvider),
                ),
              AsyncValue(:final value) when value != null => _Results(
                  query: text,
                  articles: value,
                  suggestions: ref.watch(titleSuggestionsProvider),
                  answer: answer,
                  onOpenAnswer: _remember,
                  onOpen: (a) {
                    _remember();
                    context.push(Routes.article(a.id));
                  },
                ),
              // No searchable words yet (empty, or only "why do…").
              AsyncData() => _Suggestions(onPick: (q) {
                  _setQuery(q);
                  _remember();
                }),
              _ => const SizedBox.shrink(),
            },
          ),
        ],
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({
    required this.query,
    required this.articles,
    required this.onOpen,
    this.suggestions = const [],
    this.answer,
    this.onOpenAnswer,
  });

  final String query;
  final List<Article> articles;

  /// Title matches for partly typed words, shown above the results when
  /// they add something.
  final List<Article> suggestions;
  final ValueChanged<Article> onOpen;

  /// A short answer shown above the articles, for questions.
  final Answer? answer;
  final VoidCallback? onOpenAnswer;

  @override
  Widget build(BuildContext context) => Consumer(builder: (context, ref, _) {
    final l10n = context.l10n;
    final answer = this.answer;
    final chosen = ref.watch(searchCategoryProvider);
    final chosenType = ref.watch(searchTypeProvider);
    final visible = ref.watch(searchVisibleProvider);
    // The answer's own article comes first.
    final sorted = answer == null
        ? articles
        : [
            ...articles.where((a) => a.id == answer.articleId),
            ...articles.where((a) => a.id != answer.articleId),
          ];
    // Filters by top-level subject; a sub-subject counts for its parent.
    final tree = ref.watch(categoriesProvider).value ?? const <Category>[];
    final categoryIds = <String>{for (final a in sorted) tree.rootOf(a.categoryId)}.toList();
    final types = <ContentType>{for (final a in sorted) a.contentType}.toList();
    final shown = [
      for (final a in sorted)
        if ((chosen == null || tree.rootOf(a.categoryId) == chosen) &&
            (chosenType == null || a.contentType == chosenType))
          a,
    ];
    final found = {for (final a in articles) a.id};
    final extra = [
      for (final s in suggestions)
        if (!found.contains(s.id)) s,
    ];
    if (articles.isEmpty && answer == null && extra.isEmpty) {
      return MessageView(
        icon: Icons.travel_explore,
        title: l10n.searchNoResults(query.trim()),
        message: l10n.searchNoResultsHint,
      );
    }
    Widget tile(Article a, {bool suggestion = false}) => ArticleTile(
      title: a.title,
      subtitle: suggestion ? null : a.summary,
      categoryId: a.categoryId,
      onTap: () => onOpen(a),
    );
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.only(bottom: 8),
      children: [
        if (answer != null) AnswerCard(answer: answer, onOpen: onOpenAnswer),
        if (extra.isNotEmpty) ...[
          _Heading(l10n.searchTitleSuggestions),
          for (final a in extra) tile(a, suggestion: true),
          if (shown.isNotEmpty) _Heading(l10n.searchResultsHeading),
        ],
        if (categoryIds.length > 1)
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                ChoiceChip(
                  label: Text(l10n.searchAllSubjects),
                  selected: chosen == null,
                  onSelected: (_) => ref.read(searchCategoryProvider.notifier).state = null,
                ),
                for (final id in categoryIds)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: ChoiceChip(
                      label: Text(ref.watch(categoryProvider(id))?.title ?? id),
                      selected: chosen == id,
                      onSelected: (_) => ref.read(searchCategoryProvider.notifier).state = id,
                    ),
                  ),
              ],
            ),
          ),
        if (types.length > 1)
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                ChoiceChip(
                  label: Text(l10n.searchAllTypes),
                  selected: chosenType == null,
                  onSelected: (_) => ref.read(searchTypeProvider.notifier).state = null,
                ),
                for (final t in types)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: ChoiceChip(
                      avatar: Icon(contentTypeIcon(t), size: 18),
                      label: Text(contentTypeLabel(l10n, t)),
                      selected: chosenType == t,
                      onSelected: (_) => ref.read(searchTypeProvider.notifier).state = t,
                    ),
                  ),
              ],
            ),
          ),
        for (final (i, a) in shown.take(visible).indexed) ...[
          if (i > 0) const Divider(indent: 82, height: 1),
          tile(a),
        ],
        if (shown.length > visible)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Center(
              child: OutlinedButton(
                onPressed: () => ref.read(searchVisibleProvider.notifier).state = visible + searchPageSize,
                child: Text(l10n.searchShowMore(shown.length - visible)),
              ),
            ),
          ),
      ],
    );
  });
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
      child: Text(text, style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
    );
  }
}

class _Suggestions extends ConsumerWidget {
  const _Suggestions({required this.onPick});

  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final recent = ref.watch(recentSearchesProvider);
    final suggestions = [
      l10n.searchSuggestion1,
      l10n.searchSuggestion2,
      l10n.searchSuggestion3,
    ];

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (recent.isNotEmpty) ...[
          Row(
            children: [
              Expanded(
                child: Text(l10n.searchRecent, style: theme.textTheme.titleSmall),
              ),
              TextButton(
                onPressed: () =>
                    ref.read(recentSearchesProvider.notifier).clear(),
                child: Text(l10n.searchClearRecent),
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final q in recent)
                InputChip(
                  avatar: const Icon(Icons.history, size: 18),
                  label: Text(q),
                  onPressed: () => onPick(q),
                ),
            ],
          ),
          const SizedBox(height: 28),
        ],
        Text(l10n.searchTryAsking, style: theme.textTheme.titleSmall),
        const SizedBox(height: 10),
        for (final q in suggestions)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Material(
              color: theme.colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => onPick(q),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Icon(Icons.help_outline, color: theme.colorScheme.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(q, style: theme.textTheme.bodyLarge),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
