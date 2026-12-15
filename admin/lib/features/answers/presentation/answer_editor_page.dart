import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/auth/staff.dart';
import '../../../core/model/localized_text.dart';
import '../../../core/model/slug.dart';
import '../../../core/model/workflow.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/content_editor.dart';
import '../../../core/widgets/workflow_widgets.dart';
import '../data/answer_codec.dart';
import '../../../core/widgets/localized_field.dart';
import '../../articles/data/articles_repository.dart';
import '../../articles/presentation/widgets/article_picker.dart';
import '../data/answers_repository.dart';
import '../domain/answer_draft.dart';

class AnswerEditorPage extends ConsumerStatefulWidget {
  const AnswerEditorPage({super.key, required this.id});
  final String? id;

  @override
  ConsumerState<AnswerEditorPage> createState() => _AnswerEditorPageState();
}

class _AnswerEditorPageState extends ConsumerState<AnswerEditorPage> {
  AnswerDraft? _original;
  AnswerDraft _draft = const AnswerDraft(id: '');
  String? _articleTitle;
  bool _loading = true;
  bool _saving = false;
  bool _idEdited = false;
  Object? _loadError;

  bool get _isNew => widget.id == null;

  @override
  void initState() {
    super.initState();
    reportUnsaved(this, ref, false);
    _load();
  }

  Future<void> _load() async {
    if (_isNew) {
      final all = ref.read(answersProvider).value ?? const [];
      _draft = AnswerDraft(
        id: '',
        order: all.isEmpty ? 10 : all.map((a) => a.order).reduce((a, b) => a > b ? a : b) + 10,
      );
      setState(() => _loading = false);
      return;
    }
    try {
      final a = await ref.read(answersRepositoryProvider).get(widget.id!);
      if (a == null) throw StateError('No answer "${widget.id}".');
      final titles = a.articleId == null
          ? const <String, String>{}
          : await ref.read(articlesRepositoryProvider).titles([a.articleId!]);
      setState(() {
        _original = a;
        _draft = a;
        _articleTitle = titles[a.articleId];
      });
    } catch (e) {
      setState(() => _loadError = e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _update(AnswerDraft next) {
    setState(() => _draft = next);
    final dirty = next != (_original ?? next.copyWith(question: LocalizedText.empty));
    reportUnsaved(this, ref, dirty);
  }

  List<String> _problems() => [
        if (_isNew && !docIdPattern.hasMatch(_draft.id)) 'Id must be a-z, 0-9 and hyphens.',
        if (_draft.question.enValue.isEmpty) 'English question is required.',
        if (_draft.answer.enValue.isEmpty) 'English answer is required.',
        for (final (name, t) in [('Answer', _draft.answer), ('Younger answer', _draft.juniorAnswer)])
          if (t.enValue.length > AnswerDraft.maxAnswerLength || t.viValue.length > AnswerDraft.maxAnswerLength)
            '$name is longer than ${AnswerDraft.maxAnswerLength} characters; keep it to two or three sentences.',
        if (_draft.articleId == null) 'Choose the article that explains it.',
        if (_draft.searchTerms.length < 2) 'Add keywords: readers need at least two words to match.',
      ];

  Future<void> _run(WorkflowAction action) async {
    final result = await runWorkflowSave(
      context,
      ref,
      action: action,
      problems: _problems(),
      what: 'answer',
      label: _draft.question.en,
      setSaving: (v) => setState(() => _saving = v),
      save: (extras) async {
        final repo = ref.read(answersRepositoryProvider);
        await repo.save(edited: _draft, original: _original, staff: ref.read(currentStaffProvider), action: action, note: extras.note, scheduledAt: extras.at);
        return repo.get(_draft.id);
      },
    );
    if (result == null || !mounted) return;
    if (_isNew) {
      context.go(Paths.answer(_draft.id));
    } else {
      setState(() {
        _original = result.item;
        _draft = result.item ?? _draft;
      });
    }
  }

  Future<void> _delete() async {
    final gone = await confirmAndDelete(
      context,
      ref,
      title: 'Delete this answer?',
      message: 'Search stops showing it straight away.',
      id: _draft.id,
      delete: () => ref.read(answersRepositoryProvider).delete(_draft.id),
    );
    if (gone && mounted) context.go(Paths.answers);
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

    return ListView(
      padding: const EdgeInsets.fromLTRB(32, 28, 40, 48),
      children: [
        EditorHeader(
          title: _isNew ? 'New answer' : _draft.question.en,
          onBack: () => context.go(Paths.answers),
          status: _original?.status,
        ),
        const SizedBox(height: 20),
        if (_original != null) WorkflowBanner(stored: _original!.passthrough),
        if (!editable) const ReadOnlyNotice('Published answers can only be changed by an admin.'),
        SectionCard(
          title: 'Question and answer',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LocalizedField(
                label: 'Question',
                value: _draft.question,
                requiredEn: true,
                enabled: editable,
                onChanged: (v) {
                  var next = _draft.copyWith(question: v);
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
                label: 'Answer (two or three sentences)',
                value: _draft.answer,
                requiredEn: true,
                maxLines: 4,
                enabled: editable,
                onChanged: (v) => _update(_draft.copyWith(answer: v)),
              ),
              const SizedBox(height: 12),
              LocalizedField(
                label: 'Answer for younger readers (optional)',
                value: _draft.juniorAnswer,
                maxLines: 3,
                enabled: editable,
                onChanged: (v) => _update(_draft.copyWith(juniorAnswer: v)),
              ),
            ],
          ),
        ),
        SectionCard(
          title: 'Matching',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(_draft.articleId == null
                        ? 'No article yet'
                        : 'Read more: ${_articleTitle ?? _draft.articleId}'),
                  ),
                  TextButton(
                    onPressed: editable
                        ? () async {
                            final a = await pickArticle(context, title: 'Article that explains the answer');
                            if (a == null) return;
                            _articleTitle = a.title.en;
                            _update(_draft.copyWith(articleId: a.id));
                          }
                        : null,
                    child: const Text('Choose article'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SyncedTextField(
                label: 'Extra keywords (comma-separated)',
                helper: 'Other words readers might type, e.g. "eruption, lava".',
                value: _draft.keywords.join(', '),
                enabled: editable,
                onChanged: (v) => _update(_draft.copyWith(
                  keywords: [for (final k in v.split(',')) if (k.trim().isNotEmpty) k.trim()],
                )),
              ),
              const SizedBox(height: 8),
              Text('Matches: ${_draft.searchTerms.join(', ')}', style: theme.textTheme.bodySmall),
            ],
          ),
        ),
        WorkflowActionsCard(
          problems: problems,
          saving: _saving,
          actions: actions,
          onRun: _run,
          onDelete: canDelete(staff, _original) ? _delete : null,
          deleteLabel: 'Delete answer',
        ),
        if (_original != null)
          HistoryCard(
            doc: ref.read(answersRepositoryProvider).docRef(_draft.id),
            describe: (snap) => AnswerCodec.fromDoc(_draft.id, snap).question.en,
            onLoad: (snap) => _update(AnswerCodec.fromDoc(_draft.id, snap).copyWith(status: _draft.status)),
          ),
      ],
    );
  }
}
