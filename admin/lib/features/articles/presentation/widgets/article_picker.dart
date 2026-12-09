import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/model/content_status.dart';
import '../../../../core/widgets/common.dart';
import '../../data/articles_repository.dart';
import '../../domain/article_draft.dart';

/// Finds an article by title or keyword. Returns null when cancelled.
Future<ArticleDraft?> pickArticle(BuildContext context, {String title = 'Choose an article', Set<String> exclude = const {}}) =>
    showDialog<ArticleDraft>(
      context: context,
      builder: (_) => _ArticlePickerDialog(title: title, exclude: exclude),
    );

class _ArticlePickerDialog extends ConsumerStatefulWidget {
  const _ArticlePickerDialog({required this.title, required this.exclude});
  final String title;
  final Set<String> exclude;

  @override
  ConsumerState<_ArticlePickerDialog> createState() => _ArticlePickerDialogState();
}

class _ArticlePickerDialogState extends ConsumerState<_ArticlePickerDialog> {
  Timer? _debounce;
  List<ArticleDraft>? _results;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _search('');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String q) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () => _search(q));
  }

  Future<void> _search(String q) async {
    try {
      final r = await ref.read(articlesRepositoryProvider).page(search: q, limit: 30);
      if (mounted) setState(() => _results = r.items.where((a) => !widget.exclude.contains(a.id)).toList());
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(widget.title),
        content: SizedBox(
          width: 520,
          height: 420,
          child: Column(
            children: [
              TextField(
                autofocus: true,
                onChanged: _onChanged,
                decoration: const InputDecoration(prefixIcon: Icon(Icons.search), labelText: 'Search'),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: _error != null
                    ? Center(child: Text(errorMessage(_error!)))
                    : _results == null
                        ? const Center(child: CircularProgressIndicator())
                        : ListView(
                            children: [
                              for (final a in _results!)
                                ListTile(
                                  title: Text(a.title.en),
                                  subtitle: Text(a.id),
                                  trailing: a.status == ContentStatus.published ? null : StatusChip(a.status),
                                  onTap: () => Navigator.pop(context, a),
                                ),
                            ],
                          ),
              ),
            ],
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel'))],
      );
}
