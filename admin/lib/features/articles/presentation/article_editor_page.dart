import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/auth/staff.dart';
import '../../../core/model/localized_text.dart';
import '../../../core/model/search_terms.dart';
import '../../../core/model/slug.dart';
import '../../../core/model/workflow.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/localized_field.dart';
import '../../../core/widgets/unsaved_changes.dart';
import '../../categories/data/categories_repository.dart';
import '../../sources/data/sources_repository.dart';
import '../data/articles_repository.dart';
import '../domain/article_checks.dart';
import '../domain/article_draft.dart';
import 'widgets/article_picker.dart';
import 'widgets/hero_editor.dart';

/// Creates ([id] null) or edits an article, English and Vietnamese side by side.
class ArticleEditorPage extends ConsumerStatefulWidget {
  const ArticleEditorPage({super.key, required this.id});
  final String? id;

  @override
  ConsumerState<ArticleEditorPage> createState() => _ArticleEditorPageState();
}

class _ArticleEditorPageState extends ConsumerState<ArticleEditorPage> {
  ArticleDraft? _original;
  ArticleDraft _draft = const ArticleDraft(id: '');
  bool _loading = true;
  bool _saving = false;
  bool _idEdited = false;
  Object? _loadError;
  Map<String, String> _relatedTitles = {};

  bool get _isNew => widget.id == null;

  @override
  void initState() {
    super.initState();
    // A fresh editor starts clean, whatever the last one left behind.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(unsavedChangesProvider.notifier).set(false);
    });
    _load();
  }

  Future<void> _load() async {
    if (_isNew) {
      setState(() => _loading = false);
      return;
    }
    try {
      final a = await ref.read(articlesRepositoryProvider).get(widget.id!);
      if (a == null) throw StateError('No article "${widget.id}".');
      final titles = await ref.read(articlesRepositoryProvider).titles(a.relatedIds);
      setState(() {
        _original = a;
        _draft = a;
        _relatedTitles = titles;
      });
    } catch (e) {
      setState(() => _loadError = e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _update(ArticleDraft next) {
    setState(() => _draft = next);
    final baseline = _original ?? const ArticleDraft(id: '');
    final dirty = _isNew ? next.copyWith(id: '') != baseline : next != baseline;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(unsavedChangesProvider.notifier).set(dirty);
    });
  }

  Future<void> _run(WorkflowAction action) async {
    final staff = ref.read(currentStaffProvider);
    final checks = checkArticle(_draft, isNew: _isNew, categoryIds: _categoryIds());
    if (!checks.canSave) {
      showError(context, checks.firstWhere((c) => c.level == CheckLevel.error).message);
      return;
    }
    if (action == WorkflowAction.publish && !checks.canPublish) {
      showError(context, 'Fix the items marked "Before publishing" first.');
      return;
    }
    if (action == WorkflowAction.archive &&
        !await confirm(context,
            title: 'Archive this article?',
            message: 'Readers will no longer see it. You can publish it again later.',
            action: 'Archive')) {
      return;
    }
    setState(() => _saving = true);
    try {
      final repo = ref.read(articlesRepositoryProvider);
      await repo.save(edited: _draft, original: _original, staff: staff, action: action);
      final saved = await repo.get(_draft.id);
      ref.read(unsavedChangesProvider.notifier).set(false);
      if (!mounted) return;
      showDone(context, '${action == WorkflowAction.save ? 'Saved' : action.label} · ${_draft.title.en}');
      if (_isNew) {
        context.go(Paths.article(_draft.id));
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
    final ok = await confirm(
      context,
      title: 'Delete "${_draft.title.en}"?',
      message: 'This removes the article for everyone and can\'t be undone. Archiving hides it instead.',
      typeToConfirm: _draft.id,
    );
    if (!ok || !mounted) return;
    try {
      await ref.read(articlesRepositoryProvider).delete(_draft.id);
      ref.read(unsavedChangesProvider.notifier).set(false);
      if (mounted) context.go(Paths.articles);
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  Set<String>? _categoryIds() => ref.read(categoriesProvider).value?.map((c) => c.id).toSet();

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_loadError != null) {
      return Center(child: Text(errorMessage(_loadError!)));
    }
    final staff = ref.watch(currentStaffProvider);
    final actions = allowedActions(staff, _original?.status);
    final editable = actions.contains(WorkflowAction.save);
    final checks = checkArticle(_draft, isNew: _isNew,
        categoryIds: ref.watch(categoriesProvider).value?.map((c) => c.id).toSet());

    final main = [
      if (!editable)
        _Banner('Published and archived articles can only be changed by an admin.'),
      if (_draft.packageId != null)
        _Banner('Imported from package "${_draft.packageId}". Re-importing that package will replace edits made here.'),
      _basics(editable),
      SectionCard(
        title: 'Picture',
        subtitle: 'Shown at the top of the article, with tappable labels.',
        child: HeroEditor(
          docId: _draft.id,
          hero: _draft.hero,
          enabled: editable,
          onChanged: (h) => _update(_draft.copyWith(hero: h)),
        ),
      ),
      SectionCard(
        title: 'Sections',
        child: ListEditor<SectionDraft>(
          items: _draft.sections,
          enabled: editable,
          addLabel: 'Add section',
          itemTitle: (i) => 'Section ${i + 1}',
          create: () => const SectionDraft(),
          onChanged: (v) => _update(_draft.copyWith(sections: v)),
          itemBuilder: (context, i, s, update) => Column(
            children: [
              LocalizedField(label: 'Heading', value: s.heading, enabled: editable,
                  onChanged: (v) => update(s.copyWith(heading: v))),
              const SizedBox(height: 8),
              LocalizedField(label: 'Text', value: s.body, maxLines: 10, enabled: editable, requiredEn: true,
                  onChanged: (v) => update(s.copyWith(body: v))),
              const SizedBox(height: 8),
              LocalizedField(
                label: 'Younger readers\' text',
                value: s.juniorBody,
                maxLines: 6,
                enabled: editable,
                helper: 'Optional simpler version for the "Younger" reading level.',
                onChanged: (v) => update(s.copyWith(juniorBody: v)),
              ),
            ],
          ),
        ),
      ),
      SectionCard(
        title: 'Key facts',
        child: ListEditor<KeyFactDraft>(
          items: _draft.keyFacts,
          enabled: editable,
          addLabel: 'Add key fact',
          create: () => const KeyFactDraft(),
          onChanged: (v) => _update(_draft.copyWith(keyFacts: v)),
          itemBuilder: (context, i, f, update) => Column(
            children: [
              LocalizedField(label: 'Label', value: f.label, enabled: editable,
                  onChanged: (v) => update(f.copyWith(label: v))),
              const SizedBox(height: 8),
              LocalizedField(label: 'Value', value: f.value, enabled: editable,
                  onChanged: (v) => update(f.copyWith(value: v))),
            ],
          ),
        ),
      ),
      SectionCard(
        title: 'Glossary',
        subtitle: 'Words readers can tap for a definition. Each must appear in the text, in that language.',
        child: ListEditor<GlossaryDraft>(
          items: _draft.glossary,
          enabled: editable,
          addLabel: 'Add word',
          create: () => const GlossaryDraft(),
          onChanged: (v) => _update(_draft.copyWith(glossary: v)),
          itemBuilder: (context, i, g, update) => Column(
            children: [
              LocalizedField(label: 'Word', value: g.term, enabled: editable,
                  onChanged: (v) => update(g.copyWith(term: v))),
              const SizedBox(height: 8),
              LocalizedField(label: 'Definition', value: g.definition, maxLines: 3, enabled: editable,
                  onChanged: (v) => update(g.copyWith(definition: v))),
            ],
          ),
        ),
      ),
      SectionCard(
        title: 'Sources',
        subtitle: 'Shown as text under the article (no links, until there is a parental gate).',
        child: ListEditor<SourceRef>(
          items: _draft.sources,
          enabled: editable,
          addLabel: 'Add source',
          create: () => const SourceRef(),
          onChanged: (v) => _update(_draft.copyWith(sources: v)),
          itemBuilder: (context, i, s, update) => Row(
            children: [
              Expanded(
                child: SyncedTextField(label: 'Title', value: s.title, enabled: editable,
                    onChanged: (v) => update(s.copyWith(title: v))),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SyncedTextField(label: 'Web address (optional)', value: s.url, enabled: editable,
                    onChanged: (v) => update(s.copyWith(url: v))),
              ),
            ],
          ),
        ),
      ),
    ];

    final side = [
      _statusCard(staff, actions, checks),
      _checksCard(checks),
      _detailsCard(editable),
      _relatedCard(editable),
      _searchCard(editable),
      _creditCard(editable),
    ];

    return LayoutBuilder(
      builder: (context, c) {
        final header = Padding(
          padding: const EdgeInsets.fromLTRB(32, 28, 40, 12),
          child: Row(
            children: [
              IconButton(
                tooltip: 'Back to articles',
                onPressed: () => context.go(Paths.articles),
                icon: const Icon(Icons.arrow_back),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _isNew ? 'New article' : (_draft.title.en.isEmpty ? _draft.id : _draft.title.en),
                  style: Theme.of(context).textTheme.headlineMedium,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (_original != null) StatusChip(_original!.status),
            ],
          ),
        );
        if (c.maxWidth >= 1100) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              header,
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: ListView(padding: const EdgeInsets.fromLTRB(40, 12, 12, 48), children: main)),
                    SizedBox(
                      width: 380,
                      child: ListView(padding: const EdgeInsets.fromLTRB(12, 12, 40, 48), children: side),
                    ),
                  ],
                ),
              ),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            header,
            Expanded(
              child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 48), children: [...side.take(2), ...main, ...side.skip(2)]),
            ),
          ],
        );
      },
    );
  }

  Widget _basics(bool editable) => SectionCard(
        title: 'Basics',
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
            if (_isNew)
              SyncedTextField(
                label: 'Id (part of the article\'s address; can\'t be changed later)',
                value: _draft.id,
                error: _draft.id.isEmpty || docIdPattern.hasMatch(_draft.id) ? null : 'Use a-z, 0-9 and hyphens',
                onChanged: (v) {
                  _idEdited = true;
                  _update(_draft.copyWith(id: v.trim()));
                },
              )
            else
              Text('Id: ${_draft.id}', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 12),
            LocalizedField(
              label: 'Summary',
              value: _draft.summary,
              maxLines: 4,
              enabled: editable,
              helper: 'One or two sentences shown in lists and previews.',
              onChanged: (v) => _update(_draft.copyWith(summary: v)),
            ),
            const SizedBox(height: 12),
            LocalizedField(
              label: 'Younger readers\' summary',
              value: _draft.juniorSummary,
              maxLines: 3,
              enabled: editable,
              onChanged: (v) => _update(_draft.copyWith(juniorSummary: v)),
            ),
          ],
        ),
      );

  Widget _statusCard(Staff staff, List<WorkflowAction> actions, List<Check> checks) {
    final o = _original;
    final theme = Theme.of(context);
    final contentChanged = o != null && _draft.contentOnly != o.contentOnly;
    return SectionCard(
      title: 'Status',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (o == null)
            const Text('Not saved yet. New articles start as drafts.')
          else ...[
            Row(children: [StatusChip(o.status)]),
            const SizedBox(height: 8),
            Text(o.isReviewed
                ? 'Reviewed ${formatDate(o.reviewedAt!.toDate())}${o.reviewedBy == staff.uid ? ' by you' : ''}'
                : 'Not reviewed yet'),
            if (o.publishedAt != null) Text('First published ${formatDate(o.publishedAt!.toDate())}'),
            Text('Last changed ${formatDateTime(o.updatedAt?.toDate())}${o.updatedBy == staff.uid ? ' by you' : ''}',
                style: theme.textTheme.bodySmall),
            if (o.isReviewed && contentChanged)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('Saving these changes clears the review sign-off.',
                    style: TextStyle(color: theme.colorScheme.tertiary)),
              ),
          ],
          const SizedBox(height: 12),
          if (_saving) const LinearProgressIndicator(),
          for (final a in actions)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: a == WorkflowAction.save || a == WorkflowAction.publish
                  ? FilledButton(onPressed: _saving ? null : () => _run(a), child: Text(a.label))
                  : OutlinedButton(onPressed: _saving ? null : () => _run(a), child: Text(a.label)),
            ),
          if (staff.isAdmin && o != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: TextButton(
                style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error),
                onPressed: _saving ? null : _delete,
                child: const Text('Delete article'),
              ),
            ),
        ],
      ),
    );
  }

  Widget _checksCard(List<Check> checks) {
    final theme = Theme.of(context);
    return SectionCard(
      title: 'Checks',
      child: checks.isEmpty
          ? const Text('Ready to publish.')
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final c in checks)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          switch (c.level) {
                            CheckLevel.error => Icons.error_outline,
                            CheckLevel.blocksPublish => Icons.do_not_disturb_on_outlined,
                            CheckLevel.warning => Icons.info_outline,
                          },
                          size: 18,
                          color: switch (c.level) {
                            CheckLevel.error => theme.colorScheme.error,
                            CheckLevel.blocksPublish => Colors.orange.shade800,
                            CheckLevel.warning => theme.colorScheme.onSurfaceVariant,
                          },
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${c.level == CheckLevel.blocksPublish ? 'Before publishing: ' : ''}${c.message}',
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }

  Widget _detailsCard(bool editable) {
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final known = categories.any((c) => c.id == _draft.categoryId);
    return SectionCard(
      title: 'Details',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: known ? _draft.categoryId : null,
            decoration: const InputDecoration(labelText: 'Category *'),
            items: [
              for (final c in categories)
                DropdownMenuItem(value: c.id, child: Text(c.title.vi.isEmpty ? c.title.en : '${c.title.en} · ${c.title.vi}')),
            ],
            onChanged: editable ? (v) => _update(_draft.copyWith(categoryId: v ?? '')) : null,
          ),
          const SizedBox(height: 12),
          SyncedTextField(
            label: 'Reading time (minutes)',
            value: '${_draft.readingMinutes}',
            enabled: editable,
            keyboardType: TextInputType.number,
            onChanged: (v) {
              final n = int.tryParse(v.trim());
              if (n != null && n > 0 && n < 120) _update(_draft.copyWith(readingMinutes: n));
            },
          ),
        ],
      ),
    );
  }

  Widget _relatedCard(bool editable) => SectionCard(
        title: 'Keep exploring',
        subtitle: 'Related articles shown at the end.',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final id in _draft.relatedIds)
                  InputChip(
                    label: Text(_relatedTitles[id] ?? '$id (not found)'),
                    onDeleted: editable
                        ? () => _update(_draft.copyWith(relatedIds: [..._draft.relatedIds]..remove(id)))
                        : null,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: editable
                    ? () async {
                        final a = await pickArticle(context,
                            title: 'Add a related article', exclude: {_draft.id, ..._draft.relatedIds});
                        if (a == null) return;
                        _relatedTitles = {..._relatedTitles, a.id: a.title.en};
                        _update(_draft.copyWith(relatedIds: [..._draft.relatedIds, a.id]));
                      }
                    : null,
                icon: const Icon(Icons.add),
                label: const Text('Add'),
              ),
            ),
          ],
        ),
      );

  Widget _searchCard(bool editable) {
    final fromTitle = searchTermsFor([_draft.title.en, _draft.title.vi]);
    return SectionCard(
      title: 'Search words',
      subtitle: 'Words from both titles are added automatically. Add others readers might type.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final t in fromTitle) Chip(label: Text(t), visualDensity: VisualDensity.compact),
              for (final k in _draft.keywords)
                InputChip(
                  label: Text(k),
                  onDeleted: editable ? () => _update(_draft.copyWith(keywords: [..._draft.keywords]..remove(k))) : null,
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (editable)
            TextField(
              decoration: const InputDecoration(labelText: 'Add words (press Enter)'),
              onSubmitted: (v) {
                final add = searchTermsFor([v]).where((w) => !fromTitle.contains(w) && !_draft.keywords.contains(w));
                if (add.isNotEmpty) _update(_draft.copyWith(keywords: [..._draft.keywords, ...add]));
              },
            ),
        ],
      ),
    );
  }

  Widget _creditCard(bool editable) {
    final sources = ref.watch(contentSourcesProvider).value ?? const [];
    final known = sources.any((s) => s.id == _draft.sourceId);
    return SectionCard(
      title: 'Credit',
      subtitle: 'Shown under the article. Required by content licences.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DropdownButtonFormField<String?>(
            isExpanded: true,
            initialValue: known ? _draft.sourceId : null,
            decoration: const InputDecoration(labelText: 'Content source'),
            items: [
              const DropdownMenuItem(value: null, child: Text('None (own content)')),
              for (final s in sources) DropdownMenuItem(value: s.id, child: Text(s.name.en)),
            ],
            onChanged: editable
                ? (id) {
                    final s = sources.where((x) => x.id == id).firstOrNull;
                    _update(_draft.copyWith(
                      sourceId: id,
                      creditLine: s?.creditLine ?? LocalizedText.empty,
                    ));
                  }
                : null,
          ),
          const SizedBox(height: 12),
          LocalizedField(
            label: 'Credit line',
            value: _draft.creditLine,
            enabled: editable,
            maxLines: 2,
            onChanged: (v) => _update(_draft.copyWith(creditLine: v)),
          ),
        ],
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Card(
        color: Theme.of(context).colorScheme.secondaryContainer,
        margin: const EdgeInsets.only(bottom: 16),
        child: Padding(padding: const EdgeInsets.all(12), child: Text(text)),
      );
}
