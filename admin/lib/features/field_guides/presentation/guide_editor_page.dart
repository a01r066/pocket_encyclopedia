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
import '../data/guide_codec.dart';
import '../../../core/widgets/localized_field.dart';
import '../../../core/widgets/unsaved_changes.dart';
import '../../articles/data/articles_repository.dart';
import '../../articles/presentation/widgets/article_picker.dart';
import '../data/guides_repository.dart';
import '../domain/guide_draft.dart';

class GuideEditorPage extends ConsumerStatefulWidget {
  const GuideEditorPage({super.key, required this.id});
  final String? id;

  /// Keeps downloads small on phones.
  static const maxArticles = 60;

  @override
  ConsumerState<GuideEditorPage> createState() => _GuideEditorPageState();
}

class _GuideEditorPageState extends ConsumerState<GuideEditorPage> {
  GuideDraft? _original;
  GuideDraft _draft = const GuideDraft(id: '');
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
      final guides = ref.read(guidesProvider).value ?? const [];
      _draft = GuideDraft(
        id: '',
        order: guides.isEmpty ? 10 : guides.map((g) => g.order).reduce((a, b) => a > b ? a : b) + 10,
      );
      setState(() => _loading = false);
      return;
    }
    try {
      final g = await ref.read(guidesRepositoryProvider).get(widget.id!);
      if (g == null) throw StateError('No field guide "${widget.id}".');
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

  void _update(GuideDraft next) {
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
        if (_draft.articleIds.length > GuideEditorPage.maxArticles)
          'At most ${GuideEditorPage.maxArticles} articles per guide.',
        if (_draft.coverUrl case final url? when !url.startsWith('https://'))
          'Cover picture must be an https:// link.',
      ];

  Future<void> _run(WorkflowAction action) async {
    final problems = _problems();
    if (problems.isNotEmpty) {
      showError(context, problems.first);
      return;
    }
    final extras = await askWorkflowExtras(context, action, what: 'field guide');
    if (extras == null || !mounted) return;
    setState(() => _saving = true);
    try {
      final repo = ref.read(guidesRepositoryProvider);
      await repo.save(edited: _draft, original: _original, staff: ref.read(currentStaffProvider), action: action, note: extras.note, scheduledAt: extras.at);
      final saved = await repo.get(_draft.id);
      ref.read(unsavedChangesProvider.notifier).set(false);
      if (!mounted) return;
      showDone(context, '${action == WorkflowAction.save ? 'Saved' : action.label} · ${_draft.title.en}');
      if (_isNew) {
        context.go(Paths.guide(_draft.id));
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
      await ref.read(guidesRepositoryProvider).delete(_draft.id);
      ref.read(unsavedChangesProvider.notifier).set(false);
      if (mounted) context.go(Paths.guides);
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  Future<void> _addArticle() async {
    final a = await pickArticle(context,
        title: 'Add an article to this guide', exclude: _draft.articleIds.toSet());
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
    final willBump = _original != null &&
        GuidesRepository.nextVersion(_draft, _original) != _original!.version;

    return ListView(
      padding: const EdgeInsets.fromLTRB(32, 28, 40, 48),
      children: [
        Row(
          children: [
            IconButton(onPressed: () => context.go(Paths.guides), icon: const Icon(Icons.arrow_back)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(_isNew ? 'New field guide' : _draft.title.en, style: theme.textTheme.headlineMedium),
            ),
            if (_original != null) StatusChip(_original!.status),
          ],
        ),
        const SizedBox(height: 20),
        if (_original != null) WorkflowBanner(stored: _original!.passthrough),
        if (!editable)
          const Card(
              child: Padding(
                  padding: EdgeInsets.all(12), child: Text('Published guides can only be changed by an admin.'))),
        SectionCard(
          title: 'Guide',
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
                  Expanded(
                    child: SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Free for everyone'),
                      subtitle: const Text('Off: readers need Premium to download it.'),
                      value: _draft.free,
                      onChanged: editable ? (v) => _update(_draft.copyWith(free: v)) : null,
                    ),
                  ),
                  const SizedBox(width: 24),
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
                'Only published articles are downloaded. '
                '${_original == null ? '' : 'Version ${_original!.version}${willBump ? ' → ${_original!.version + 1} when saved (readers are offered an update)' : ''}.'}',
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
                        tooltip: 'Remove from guide',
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
                  onPressed: editable && ids.length < GuideEditorPage.maxArticles ? _addArticle : null,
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
                      child: const Text('Delete guide'),
                    ),
                ],
              ),
            ],
          ),
        ),
        if (_original != null)
          HistoryCard(
            doc: ref.read(guidesRepositoryProvider).docRef(_draft.id),
            describe: (snap) => GuideCodec.fromDoc(_draft.id, snap).title.en,
            onLoad: (snap) => _update(GuideCodec.fromDoc(_draft.id, snap).copyWith(status: _draft.status)),
          ),
      ],
    );
  }
}
