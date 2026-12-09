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
import '../../../encyclopedia/domain/entities/article.dart';
import '../../../encyclopedia/presentation/widgets/article_tile.dart';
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
    this.answer,
    this.onOpenAnswer,
  });

  final String query;
  final List<Article> articles;
  final ValueChanged<Article> onOpen;

  /// A short answer shown above the articles, for questions.
  final Answer? answer;
  final VoidCallback? onOpenAnswer;

  @override
  Widget build(BuildContext context) {
    final answer = this.answer;
    if (answer != null) {
      // The answer's own article comes first in the list below it.
      final sorted = [
        ...articles.where((a) => a.id == answer.articleId),
        ...articles.where((a) => a.id != answer.articleId),
      ];
      return ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.only(bottom: 8),
        children: [
          AnswerCard(answer: answer, onOpen: onOpenAnswer),
          for (final (i, a) in sorted.indexed) ...[
            if (i > 0) const Divider(indent: 82, height: 1),
            ArticleTile(
              title: a.title,
              subtitle: a.summary,
              categoryId: a.categoryId,
              onTap: () => onOpen(a),
            ),
          ],
        ],
      );
    }
    if (articles.isEmpty) {
      return MessageView(
        icon: Icons.travel_explore,
        title: context.l10n.searchNoResults(query.trim()),
        message: context.l10n.searchNoResultsHint,
      );
    }
    return ListView.separated(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: articles.length,
      separatorBuilder: (_, _) => const Divider(indent: 82, height: 1),
      itemBuilder: (context, i) => ArticleTile(
        title: articles[i].title,
        subtitle: articles[i].summary,
        categoryId: articles[i].categoryId,
        onTap: () => onOpen(articles[i]),
      ),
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
