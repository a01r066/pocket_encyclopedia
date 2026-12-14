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
import '../data/path_codec.dart';
import '../../../core/widgets/localized_field.dart';
import '../../../core/widgets/unsaved_changes.dart';
import '../../articles/data/articles_repository.dart';
import '../../articles/presentation/widgets/article_picker.dart';
import '../../categories/data/categories_repository.dart';
import '../../quizzes/data/quizzes_repository.dart';
import '../data/paths_repository.dart';
import '../domain/path_draft.dart';

class PathEditorPage extends ConsumerStatefulWidget {
  const PathEditorPage({super.key, required this.id});
  final String? id;

  @override
  ConsumerState<PathEditorPage> createState() => _PathEditorPageState();
}

class _PathEditorPageState extends ConsumerState<PathEditorPage> {
  PathDraft? _original;
  PathDraft _draft = const PathDraft(id: '');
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
      final all = ref.read(pathsProvider).value ?? const [];
      _draft = PathDraft(
        id: '',
        order: all.isEmpty ? 10 : all.map((p) => p.order).reduce((a, b) => a > b ? a : b) + 10,
      );
      setState(() => _loading = false);
      return;
    }
    try {
      final p = await ref.read(pathsRepositoryProvider).get(widget.id!);
      if (p == null) throw StateError('No path "${widget.id}".');
      final titles = await ref.read(articlesRepositoryProvider).titles([for (final s in p.steps) s.articleId]);
      setState(() {
        _original = p;
        _draft = p;
        _titles.addAll(titles);
      });
    } catch (e) {
      setState(() => _loadError = e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _update(PathDraft next) {
    setState(() => _draft = next);
    final dirty = next != (_original ?? next.copyWith(title: LocalizedText.empty));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(unsavedChangesProvider.notifier).set(dirty);
    });
  }

  List<String> _problems() => [
        if (_isNew && !docIdPattern.hasMatch(_draft.id)) 'Id must be a-z, 0-9 and hyphens.',
        if (_draft.title.enValue.isEmpty) 'English title is required.',
        if (_draft.steps.length < PathDraft.minSteps) 'Add at least ${PathDraft.minSteps} articles.',
        if (_draft.steps.length > PathDraft.maxSteps) 'At most ${PathDraft.maxSteps} steps; split long paths in two.',
      ];

  Future<void> _run(WorkflowAction action) async {
    final problems = _problems();
    if (problems.isNotEmpty) {
      showError(context, problems.first);
      return;
    }
    final extras = await askWorkflowExtras(context, action, what: 'path');
    if (extras == null || !mounted) return;
    setState(() => _saving = true);
    try {
      final repo = ref.read(pathsRepositoryProvider);
      await repo.save(edited: _draft, original: _original, staff: ref.read(currentStaffProvider), action: action, note: extras.note, scheduledAt: extras.at);
      final saved = await repo.get(_draft.id);
      ref.read(unsavedChangesProvider.notifier).set(false);
      if (!mounted) return;
      showDone(context, '${action == WorkflowAction.save ? 'Saved' : action.label} · ${_draft.title.en}');
      if (_isNew) {
        context.go(Paths.path(_draft.id));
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
        message: "It disappears from the app. Readers' progress on its articles is kept.",
        typeToConfirm: _draft.id)) {
      return;
    }
    try {
      await ref.read(pathsRepositoryProvider).delete(_draft.id);
      ref.read(unsavedChangesProvider.notifier).set(false);
      if (mounted) context.go(Paths.paths);
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  Future<void> _addStep() async {
    final a = await pickArticle(context,
        title: 'Add an article to this path', exclude: {for (final s in _draft.steps) s.articleId});
    if (a == null) return;
    _titles[a.id] = a.title.en;
    _update(_draft.copyWith(steps: [..._draft.steps, PathStepDraft(articleId: a.id)]));
  }

  void _move(int from, int to) {
    final steps = [..._draft.steps];
    steps.insert(to, steps.removeAt(from));
    _update(_draft.copyWith(steps: steps));
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_loadError != null) return Center(child: Text(errorMessage(_loadError!)));
    final staff = ref.watch(currentStaffProvider);
    final actions = allowedActions(staff, _original?.status, reviewable: false, schedulable: true);
    final editable = actions.contains(WorkflowAction.save);
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final quizzes = ref.watch(quizzesProvider).value ?? const [];
    final theme = Theme.of(context);
    final problems = _problems();
    final steps = _draft.steps;

    return ListView(
      padding: const EdgeInsets.fromLTRB(32, 28, 40, 48),
      children: [
        Row(
          children: [
            IconButton(onPressed: () => context.go(Paths.paths), icon: const Icon(Icons.arrow_back)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(_isNew ? 'New learning path' : _draft.title.en, style: theme.textTheme.headlineMedium),
            ),
            if (_original != null) StatusChip(_original!.status),
          ],
        ),
        const SizedBox(height: 20),
        if (_original != null) WorkflowBanner(stored: _original!.passthrough),
        if (!editable)
          const Card(
              child: Padding(
                  padding: EdgeInsets.all(12), child: Text('Published paths can only be changed by an admin.'))),
        SectionCard(
          title: 'Path',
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
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String?>(
                      isExpanded: true,
                      initialValue: categories.any((c) => c.id == _draft.categoryId) ? _draft.categoryId : null,
                      decoration: const InputDecoration(labelText: 'Colour and icon from category'),
                      items: [
                        const DropdownMenuItem(value: null, child: Text('None')),
                        for (final c in categories) DropdownMenuItem(value: c.id, child: Text(c.title.en)),
                      ],
                      onChanged: editable
                          ? (v) => _update(v == null ? _draft.copyWith(clearCategory: true) : _draft.copyWith(categoryId: v))
                          : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String?>(
                      isExpanded: true,
                      initialValue: quizzes.any((q) => q.id == _draft.quizId) ? _draft.quizId : null,
                      decoration: const InputDecoration(labelText: 'Quiz at the end (optional)'),
                      items: [
                        const DropdownMenuItem(value: null, child: Text('None')),
                        for (final q in quizzes) DropdownMenuItem(value: q.id, child: Text(q.title.en)),
                      ],
                      onChanged: editable
                          ? (v) => _update(v == null ? _draft.copyWith(clearQuiz: true) : _draft.copyWith(quizId: v))
                          : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Free for everyone'),
                      subtitle: const Text('Off: readers need Premium to follow it.'),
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
          title: 'Steps (${steps.length})',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Readers see the steps in this order. A step is ticked once they read the article to the end.',
                style: theme.textTheme.bodySmall,
              ),
              for (final (i, step) in steps.indexed)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(padding: const EdgeInsets.only(top: 14), child: Text('${i + 1}.')),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(_titles[step.articleId] ?? step.articleId, style: theme.textTheme.titleSmall),
                            const SizedBox(height: 6),
                            LocalizedField(
                              label: 'Why this step (one sentence)',
                              value: step.note,
                              enabled: editable,
                              onChanged: (v) =>
                                  _update(_draft.copyWith(steps: [...steps]..[i] = step.copyWith(note: v))),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Move up',
                        onPressed: editable && i > 0 ? () => _move(i, i - 1) : null,
                        icon: const Icon(Icons.arrow_upward, size: 18),
                      ),
                      IconButton(
                        tooltip: 'Move down',
                        onPressed: editable && i < steps.length - 1 ? () => _move(i, i + 1) : null,
                        icon: const Icon(Icons.arrow_downward, size: 18),
                      ),
                      IconButton(
                        tooltip: 'Remove step',
                        onPressed: editable ? () => _update(_draft.copyWith(steps: [...steps]..removeAt(i))) : null,
                        icon: const Icon(Icons.close, size: 18),
                      ),
                    ],
                  ),
                ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: editable && steps.length < PathDraft.maxSteps ? _addStep : null,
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
                      child: const Text('Delete path'),
                    ),
                ],
              ),
            ],
          ),
        ),
        if (_original != null)
          HistoryCard(
            doc: ref.read(pathsRepositoryProvider).docRef(_draft.id),
            describe: (snap) => PathCodec.fromDoc(_draft.id, snap).title.en,
            onLoad: (snap) => _update(PathCodec.fromDoc(_draft.id, snap).copyWith(status: _draft.status)),
          ),
      ],
    );
  }
}
