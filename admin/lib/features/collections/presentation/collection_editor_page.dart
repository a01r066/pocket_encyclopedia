import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/auth/staff.dart';
import '../../../core/model/localized_text.dart';
import '../../../core/model/slug.dart';
import '../../../core/model/workflow.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/workflow_widgets.dart';
import '../data/collection_codec.dart';
import '../../../core/widgets/localized_field.dart';
import '../../../core/widgets/unsaved_changes.dart';
import '../../articles/data/articles_repository.dart';
import '../../articles/presentation/widgets/article_picker.dart';
import '../data/collections_repository.dart';
import '../domain/collection_draft.dart';

class CollectionEditorPage extends ConsumerStatefulWidget {
  const CollectionEditorPage({super.key, required this.id});
  final String? id;

  /// Keeps downloads small on phones.
  static const maxArticles = 30;

  @override
  ConsumerState<CollectionEditorPage> createState() => _CollectionEditorPageState();
}

class _CollectionEditorPageState extends ConsumerState<CollectionEditorPage> {
  CollectionDraft? _original;
  CollectionDraft _draft = const CollectionDraft(id: '');
  final _titles = <String, String>{};
  bool _loading = true;
  bool _saving = false;
  bool _idEdited = false;
  Object? _loadError;

  bool get _isNew => widget.id == null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(unsavedChangesProvider.notifier).set(false);
    });
    _load();
  }

  Future<void> _load() async {
    if (_isNew) {
      final collections = ref.read(collectionsProvider).value ?? const [];
      _draft = CollectionDraft(
        id: '',
        order: collections.isEmpty ? 10 : collections.map((g) => g.order).reduce((a, b) => a > b ? a : b) + 10,
      );
      setState(() => _loading = false);
      return;
    }
    try {
      final g = await ref.read(collectionsRepositoryProvider).get(widget.id!);
      if (g == null) throw StateError('No collection "${widget.id}".');
      final titles = await ref.read(articlesRepositoryProvider).titles(g.articleIds);
      setState(() {
        _original = g;
        _draft = g;
        _titles.addAll(titles);
      });
    } catch (e) {
      setState(() => _loadError = e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _update(CollectionDraft next) {
    setState(() => _draft = next);
    final dirty = next != (_original ?? next.copyWith(title: LocalizedText.empty));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(unsavedChangesProvider.notifier).set(dirty);
    });
  }

  List<String> _problems() => [
        if (_isNew && !docIdPattern.hasMatch(_draft.id)) 'Id must be a-z, 0-9 and hyphens.',
        if (_draft.title.enValue.isEmpty) 'English title is required.',
        if (_draft.articleIds.isEmpty) 'Add at least one article.',
        if (_draft.articleIds.length > CollectionEditorPage.maxArticles)
          'At most ${CollectionEditorPage.maxArticles} articles per collection.',
        if (_draft.coverUrl case final url? when !url.startsWith('https://'))
          'Cover picture must be an https:// link.',
      ];

  Future<void> _run(WorkflowAction action) async {
    final problems = _problems();
    if (problems.isNotEmpty) {
      showError(context, problems.first);
      return;
    }
    final extras = await askWorkflowExtras(context, action, what: 'collection');
    if (extras == null || !mounted) return;
    setState(() => _saving = true);
    try {
      final repo = ref.read(collectionsRepositoryProvider);
      await repo.save(edited: _draft, original: _original, staff: ref.read(currentStaffProvider), action: action, note: extras.note, scheduledAt: extras.at);
      final saved = await repo.get(_draft.id);
      ref.read(unsavedChangesProvider.notifier).set(false);
      if (!mounted) return;
      showDone(context, '${action == WorkflowAction.save ? 'Saved' : action.label} · ${_draft.title.en}');
      if (_isNew) {
        context.go(Paths.collection(_draft.id));
      } else {
        setState(() {
          _original = saved;
          _draft = saved ?? _draft;
        });
      }
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    if (!await confirm(context,
        title: 'Delete "${_draft.title.en}"?',
        message: 'Readers who downloaded it keep their copy until they remove it, '
            'but it disappears from the app.',
        typeToConfirm: _draft.id)) {
      return;
    }
    try {
      await ref.read(collectionsRepositoryProvider).delete(_draft.id);
      ref.read(unsavedChangesProvider.notifier).set(false);
      if (mounted) context.go(Paths.collections);
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  Future<void> _addArticle() async {
    final a = await pickArticle(context,
        title: 'Add an article to this collection', exclude: _draft.articleIds.toSet());
    if (a == null) return;
    _titles[a.id] = a.title.en;
    _update(_draft.copyWith(articleIds: [..._draft.articleIds, a.id]));
  }

  void _move(int from, int to) {
    final ids = [..._draft.articleIds];
    ids.insert(to, ids.removeAt(from));
    _update(_draft.copyWith(articleIds: ids));
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_loadError != null) return Center(child: Text(errorMessage(_loadError!)));
    final staff = ref.watch(currentStaffProvider);
    final actions = allowedActions(staff, _original?.status, reviewable: false, schedulable: true);
    final editable = actions.contains(WorkflowAction.save);
    final theme = Theme.of(context);
    final problems = _problems();
    final ids = _draft.articleIds;

    return ListView(
      padding: const EdgeInsets.fromLTRB(32, 28, 40, 48),
      children: [
        Row(
          children: [
            IconButton(onPressed: () => context.go(Paths.collections), icon: const Icon(Icons.arrow_back)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(_isNew ? 'New collection' : _draft.title.en, style: theme.textTheme.headlineMedium),
            ),
            if (_original != null) StatusChip(_original!.status),
          ],
        ),
        const SizedBox(height: 20),
        if (_original != null) WorkflowBanner(stored: _original!.passthrough),
        if (!editable)
          const Card(
              child: Padding(
                  padding: EdgeInsets.all(12), child: Text('Published collections can only be changed by an admin.'))),
        SectionCard(
          title: 'Collection',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LocalizedField(
                label: 'Title',
                value: _draft.title,
                requiredEn: true,
                enabled: editable,
                onChanged: (v) {
                  var next = _draft.copyWith(title: v);
                  if (_isNew && !_idEdited) next = next.copyWith(id: slugify(v.en));
                  _update(next);
                },
              ),
              const SizedBox(height: 12),
              if (_isNew) ...[
                SyncedTextField(
                  label: 'Id',
                  value: _draft.id,
                  onChanged: (v) {
                    _idEdited = true;
                    _update(_draft.copyWith(id: v.trim()));
                  },
                ),
                const SizedBox(height: 12),
              ],
              LocalizedField(
                label: 'Description',
                value: _draft.description,
                maxLines: 3,
                enabled: editable,
                onChanged: (v) => _update(_draft.copyWith(description: v)),
              ),
              const SizedBox(height: 12),
              SyncedTextField(
                label: 'Cover picture (https link, optional)',
                helper: 'Use a picture you own or have permission to use.',
                value: _draft.coverUrl ?? '',
                enabled: editable,
                onChanged: (v) => v.trim().isEmpty
                    ? _update(_draft.copyWith(clearCover: true))
                    : _update(_draft.copyWith(coverUrl: v.trim())),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  SizedBox(
                    width: 160,
                    child: SyncedTextField(
                      label: 'Order in list',
                      value: '${_draft.order}',
                      enabled: editable,
                      keyboardType: TextInputType.number,
                      onChanged: (v) {
                        final n = int.tryParse(v.trim());
                        if (n != null) _update(_draft.copyWith(order: n));
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        SectionCard(
          title: 'Articles (${ids.length})',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Readers see them in this order. Only published articles are shown.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              for (final (i, id) in ids.indexed)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Text('${i + 1}.'),
                  title: Text(_titles[id] ?? id),
                  subtitle: _titles.containsKey(id) ? Text(id) : const Text('Not found'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Move up',
                        onPressed: editable && i > 0 ? () => _move(i, i - 1) : null,
                        icon: const Icon(Icons.arrow_upward, size: 18),
                      ),
                      IconButton(
                        tooltip: 'Move down',
                        onPressed: editable && i < ids.length - 1 ? () => _move(i, i + 1) : null,
                        icon: const Icon(Icons.arrow_downward, size: 18),
                      ),
                      IconButton(
                        tooltip: 'Remove from collection',
                        onPressed: editable
                            ? () => _update(_draft.copyWith(articleIds: [...ids]..removeAt(i)))
                            : null,
                        icon: const Icon(Icons.close, size: 18),
                      ),
                    ],
                  ),
                ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: editable && ids.length < CollectionEditorPage.maxArticles ? _addArticle : null,
                  icon: const Icon(Icons.add),
                  label: const Text('Add article'),
                ),
              ),
            ],
          ),
        ),
        SectionCard(
          title: 'Save',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final p in problems) Text('• $p', style: TextStyle(color: theme.colorScheme.error)),
              if (problems.isNotEmpty) const SizedBox(height: 8),
              if (_saving) const LinearProgressIndicator(),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final a in actions)
                    a == WorkflowAction.save || a == WorkflowAction.publish
                        ? FilledButton(onPressed: _saving ? null : () => _run(a), child: Text(a.label))
                        : OutlinedButton(onPressed: _saving ? null : () => _run(a), child: Text(a.label)),
                  if (staff.isAdmin && _original != null)
                    TextButton(
                      style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error),
                      onPressed: _saving ? null : _delete,
                      child: const Text('Delete collection'),
                    ),
                ],
              ),
            ],
          ),
        ),
        if (_original != null)
          HistoryCard(
            doc: ref.read(collectionsRepositoryProvider).docRef(_draft.id),
            describe: (snap) => CollectionCodec.fromDoc(_draft.id, snap).title.en,
            onLoad: (snap) => _update(CollectionCodec.fromDoc(_draft.id, snap).copyWith(status: _draft.status)),
          ),
      ],
    );
  }
}
