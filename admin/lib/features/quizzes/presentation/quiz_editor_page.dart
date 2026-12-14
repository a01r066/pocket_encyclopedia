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
import '../data/quiz_codec.dart';
import '../../../core/widgets/localized_field.dart';
import '../../../core/widgets/unsaved_changes.dart';
import '../../articles/presentation/widgets/article_picker.dart';
import '../../categories/data/categories_repository.dart';
import '../data/quizzes_repository.dart';
import '../domain/quiz_draft.dart';

class QuizEditorPage extends ConsumerStatefulWidget {
  const QuizEditorPage({super.key, required this.id});
  final String? id;

  @override
  ConsumerState<QuizEditorPage> createState() => _QuizEditorPageState();
}

class _QuizEditorPageState extends ConsumerState<QuizEditorPage> {
  QuizDraft? _original;
  QuizDraft _draft = const QuizDraft(id: '');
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
      final quizzes = ref.read(quizzesProvider).value ?? const [];
      _draft = QuizDraft(
        id: '',
        order: quizzes.isEmpty ? 10 : quizzes.map((q) => q.order).reduce((a, b) => a > b ? a : b) + 10,
        questions: const [QuestionDraft()],
      );
      setState(() => _loading = false);
      return;
    }
    try {
      final q = await ref.read(quizzesRepositoryProvider).get(widget.id!);
      if (q == null) throw StateError('No quiz "${widget.id}".');
      setState(() {
        _original = q;
        _draft = q;
      });
    } catch (e) {
      setState(() => _loadError = e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _update(QuizDraft next) {
    setState(() => _draft = next);
    final dirty = next != (_original ?? next.copyWith(title: LocalizedText.empty));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(unsavedChangesProvider.notifier).set(dirty);
    });
  }

  List<String> _problems() => [
        if (_isNew && !docIdPattern.hasMatch(_draft.id)) 'Id must be a-z, 0-9 and hyphens.',
        if (_draft.title.enValue.isEmpty) 'English title is required.',
        if (_draft.questions.isEmpty) 'Add at least one question.',
        for (final (i, q) in _draft.questions.indexed) ...[
          if (q.prompt.enValue.isEmpty) 'Question ${i + 1} has no English text.',
          if (q.options.length < 2) 'Question ${i + 1} needs at least two answers.',
          if (q.options.any((o) => o.enValue.isEmpty)) 'Question ${i + 1} has an empty answer.',
        ],
      ];

  Future<void> _run(WorkflowAction action) async {
    final problems = _problems();
    if (problems.isNotEmpty) {
      showError(context, problems.first);
      return;
    }
    final extras = await askWorkflowExtras(context, action, what: 'quiz');
    if (extras == null || !mounted) return;
    setState(() => _saving = true);
    try {
      final repo = ref.read(quizzesRepositoryProvider);
      await repo.save(edited: _draft, original: _original, staff: ref.read(currentStaffProvider), action: action, note: extras.note, scheduledAt: extras.at);
      final saved = await repo.get(_draft.id);
      ref.read(unsavedChangesProvider.notifier).set(false);
      if (!mounted) return;
      showDone(context, '${action == WorkflowAction.save ? 'Saved' : action.label} · ${_draft.title.en}');
      if (_isNew) {
        context.go(Paths.quiz(_draft.id));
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
        message: 'Today picks that use this quiz will fall back to automatic.',
        typeToConfirm: _draft.id)) {
      return;
    }
    try {
      await ref.read(quizzesRepositoryProvider).delete(_draft.id);
      ref.read(unsavedChangesProvider.notifier).set(false);
      if (mounted) context.go(Paths.quizzes);
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_loadError != null) return Center(child: Text(errorMessage(_loadError!)));
    final staff = ref.watch(currentStaffProvider);
    final actions = allowedActions(staff, _original?.status, reviewable: false, schedulable: true);
    final editable = actions.contains(WorkflowAction.save);
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final theme = Theme.of(context);
    final problems = _problems();

    return ListView(
      padding: const EdgeInsets.fromLTRB(32, 28, 40, 48),
      children: [
        Row(
          children: [
            IconButton(onPressed: () => context.go(Paths.quizzes), icon: const Icon(Icons.arrow_back)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(_isNew ? 'New quiz' : _draft.title.en, style: theme.textTheme.headlineMedium),
            ),
            if (_original != null) StatusChip(_original!.status),
          ],
        ),
        const SizedBox(height: 20),
        if (_original != null) WorkflowBanner(stored: _original!.passthrough),
        if (!editable)
          const Card(child: Padding(padding: EdgeInsets.all(12), child: Text('Published quizzes can only be changed by an admin.'))),
        SectionCard(
          title: 'Quiz',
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
                      decoration: const InputDecoration(labelText: 'Category (optional)'),
                      items: [
                        const DropdownMenuItem(value: null, child: Text('Any')),
                        for (final c in categories) DropdownMenuItem(value: c.id, child: Text(c.title.en)),
                      ],
                      onChanged: editable ? (v) => _update(_draft.copyWith(categoryId: v)) : null,
                    ),
                  ),
                  const SizedBox(width: 12),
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
          title: 'Questions',
          child: ListEditor<QuestionDraft>(
            items: _draft.questions,
            enabled: editable,
            addLabel: 'Add question',
            itemTitle: (i) => 'Question ${i + 1}',
            create: () => const QuestionDraft(),
            onChanged: (v) => _update(_draft.copyWith(questions: v)),
            itemBuilder: (context, i, q, update) => _QuestionEditor(question: q, enabled: editable, onChanged: update),
          ),
        ),
        SectionCard(
          title: 'Save',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final p in problems)
                Text('• $p', style: TextStyle(color: theme.colorScheme.error)),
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
                      child: const Text('Delete quiz'),
                    ),
                ],
              ),
            ],
          ),
        ),
        if (_original != null)
          HistoryCard(
            doc: ref.read(quizzesRepositoryProvider).docRef(_draft.id),
            describe: (snap) => QuizCodec.fromDoc(_draft.id, snap).title.en,
            onLoad: (snap) => _update(QuizCodec.fromDoc(_draft.id, snap).copyWith(status: _draft.status)),
          ),
      ],
    );
  }
}

class _QuestionEditor extends StatelessWidget {
  const _QuestionEditor({required this.question, required this.enabled, required this.onChanged});

  final QuestionDraft question;
  final bool enabled;
  final ValueChanged<QuestionDraft> onChanged;

  @override
  Widget build(BuildContext context) {
    final q = question;
    final theme = Theme.of(context);
    final partlyTranslated = !q.optionsTranslated && q.options.any((o) => o.viValue.isNotEmpty);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LocalizedField(label: 'Question', value: q.prompt, requiredEn: true, enabled: enabled, maxLines: 2,
            onChanged: (v) => onChanged(q.copyWith(prompt: v))),
        const SizedBox(height: 12),
        Text('Answers (select the correct one)', style: theme.textTheme.labelLarge),
        RadioGroup<int>(
          groupValue: q.correctIndex,
          onChanged: (v) {
            if (enabled && v != null) onChanged(q.copyWith(correctIndex: v));
          },
          child: Column(
            children: [
              for (final (i, o) in q.options.indexed)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Radio<int>(value: i, enabled: enabled),
                      Expanded(
                        child: LocalizedField(
                          label: 'Answer ${i + 1}',
                          value: o,
                          enabled: enabled,
                          onChanged: (v) => onChanged(q.copyWith(options: [...q.options]..[i] = v)),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Remove answer',
                        onPressed: enabled && q.options.length > 2
                            ? () => onChanged(q.copyWith(
                                  options: [...q.options]..removeAt(i),
                                  correctIndex: q.correctIndex > i ? q.correctIndex - 1 : (q.correctIndex == i ? 0 : q.correctIndex),
                                ))
                            : null,
                        icon: const Icon(Icons.close, size: 18),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        if (partlyTranslated)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'Translate every answer, or Vietnamese readers will see the English answers (mixed languages are never shown).',
              style: TextStyle(color: theme.colorScheme.tertiary),
            ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: enabled && q.options.length < 6
                ? () => onChanged(q.copyWith(options: [...q.options, LocalizedText.empty]))
                : null,
            icon: const Icon(Icons.add),
            label: const Text('Add answer'),
          ),
        ),
        const SizedBox(height: 8),
        LocalizedField(label: 'Explanation (after answering)', value: q.explanation, maxLines: 3, enabled: enabled,
            onChanged: (v) => onChanged(q.copyWith(explanation: v))),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: Text(q.articleId == null ? 'No "Read more" article' : 'Read more: ${q.articleId}')),
            TextButton(
              onPressed: enabled
                  ? () async {
                      final a = await pickArticle(context, title: 'Article that explains the answer');
                      if (a != null) onChanged(q.copyWith(articleId: a.id));
                    }
                  : null,
              child: const Text('Choose article'),
            ),
            if (q.articleId != null)
              TextButton(
                onPressed: enabled ? () => onChanged(q.copyWith(articleId: null)) : null,
                child: const Text('Clear'),
              ),
          ],
        ),
      ],
    );
  }
}
