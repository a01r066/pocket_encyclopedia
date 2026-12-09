import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../app/theme.dart';
import '../../../core/model/content_status.dart';
import '../../../core/model/display_language.dart';
import '../../../core/widgets/common.dart';
import '../../categories/data/categories_repository.dart';
import '../../categories/domain/category_draft.dart';
import '../data/articles_repository.dart';
import '../domain/article_draft.dart';

class ArticlesPage extends ConsumerStatefulWidget {
  const ArticlesPage({super.key});

  @override
  ConsumerState<ArticlesPage> createState() => _ArticlesPageState();
}

class _ArticlesPageState extends ConsumerState<ArticlesPage> {
  final _search = TextEditingController();
  ContentStatus? _status;
  String? _categoryId;
  final _items = <ArticleDraft>[];
  ArticlesResult? _last;
  bool _loading = false;
  Object? _error;
  bool _initialised = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialised) return;
    _initialised = true;
    final params = GoRouterState.of(context).uri.queryParameters;
    _status = ContentStatus.values.where((s) => s.name == params['status']).firstOrNull;
    _reload();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    _items.clear();
    _last = null;
    await _loadMore();
  }

  Future<void> _loadMore() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await ref.read(articlesRepositoryProvider).page(
            status: _status,
            categoryId: _categoryId,
            search: _search.text,
            after: _last?.cursor,
          );
      setState(() {
        _items.addAll(page.items);
        _last = page;
      });
    } catch (e) {
      setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider).value ?? const <CategoryDraft>[];
    final lang = ref.watch(displayLanguageProvider);
    final categoryTitle = {for (final c in categories) c.id: c.title.shown(lang)};
    return PageFrame(
      title: 'Articles',
      subtitle: 'Search, filter and edit articles in English and Vietnamese.',
      actions: [
        FilledButton(onPressed: () => context.go(Paths.newArticle), child: const Text('New article')),
      ],
      child: ListView(
        padding: const EdgeInsets.fromLTRB(40, 0, 40, 40),
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 380,
                child: TextField(
                  controller: _search,
                  onSubmitted: (_) => _reload(),
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search titles or keywords',
                    prefixIcon: const Icon(Icons.search),
                    border: _pill,
                    enabledBorder: _pill,
                    focusedBorder: _pill.copyWith(borderSide: const BorderSide(color: AdminColors.borderStrong, width: 1.5)),
                    suffixIcon: _search.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear',
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              _search.clear();
                              _reload();
                            },
                          ),
                  ),
                ),
              ),
              FilterPill<ContentStatus>(
                label: 'Status',
                icon: Icons.flag_outlined,
                value: _status,
                anyLabel: 'Any status',
                options: {for (final s in ContentStatus.values) s: s.label},
                onChanged: (v) {
                  _status = v;
                  _reload();
                },
              ),
              FilterPill<String>(
                label: 'Category',
                icon: Icons.category_outlined,
                value: _categoryId,
                anyLabel: 'Any category',
                options: {for (final c in categories) c.id: c.title.shown(lang)},
                onChanged: (v) {
                  _categoryId = v;
                  _reload();
                },
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Text(errorMessage(_error!),
                  maxLines: 4, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AdminColors.danger)),
            ),
          if (_items.isNotEmpty)
            ListCard(
              children: [
                for (final a in _items)
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                    title: Text(a.title.en.isEmpty ? '(untitled) ${a.id}' : a.title.shown(lang)),
                    subtitle: Text([
                      categoryTitle[a.categoryId] ?? a.categoryId,
                      if (lang == 'en' && a.title.vi.isNotEmpty) a.title.vi,
                      if (lang == 'vi' && a.title.vi.isNotEmpty) a.title.en,
                      if (a.title.vi.isEmpty) 'no Vietnamese title',
                      if (a.packageId != null) 'from ${a.packageId}',
                      'changed ${formatDateTime(a.updatedAt?.toDate())}',
                    ].join(' · ')),
                    trailing: Wrap(
                      spacing: 10,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (a.isPublished && !a.isReviewed)
                          const Tooltip(
                            message: 'Published but not reviewed',
                            child: Icon(Icons.rate_review_outlined, size: 20, color: AdminColors.warning),
                          ),
                        StatusChip(a.status),
                      ],
                    ),
                    onTap: () => context.go(Paths.article(a.id)),
                  ),
              ],
            ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: _loading
                  ? const CircularProgressIndicator()
                  : (_last?.hasMore ?? false)
                      ? OutlinedButton(onPressed: _loadMore, child: const Text('Load more'))
                      : Text(_items.isEmpty ? 'No articles match.' : '${_items.length} shown',
                          style: const TextStyle(color: AdminColors.textMuted)),
            ),
          ),
        ],
      ),
    );
  }
}

final _pill = OutlineInputBorder(
  borderRadius: BorderRadius.circular(28),
  borderSide: const BorderSide(color: AdminColors.border),
);
