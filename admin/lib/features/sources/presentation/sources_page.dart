import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/staff.dart';
import '../../../core/model/slug.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/localized_field.dart';
import '../data/sources_repository.dart';
import '../domain/content_source_draft.dart';

/// Content sources (credits shown on About and under articles) and the
/// content packages imported with tool/content_package.
class SourcesPage extends ConsumerWidget {
  const SourcesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final staff = ref.watch(currentStaffProvider);
    final sources = ref.watch(contentSourcesProvider);
    final packages = ref.watch(contentPackagesProvider);
    return PageFrame(
      title: 'Sources & packages',
      subtitle: 'Content credits and the packages imported from publishers.',
      actions: [
        if (staff.isAdmin)
          FilledButton(
            onPressed: () => showDialog(context: context, builder: (_) => const _SourceDialog(existing: null)),
            child: const Text('New source'),
          ),
      ],
      child: ListView(
        padding: const EdgeInsets.fromLTRB(40, 0, 40, 40),
        children: [
          SectionCard(
            title: 'Content sources',
            subtitle: 'Who supplied content and the credit their licence requires. Listed on the app\'s About screen.',
            child: AsyncBody(
              value: sources,
              data: (list) => list.isEmpty
                  ? const Text('None yet. Articles without a source are credited to the Pocket Encyclopedia team.')
                  : Column(
                      children: [
                        for (final s in list)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(s.name.en.isEmpty ? s.id : s.name.en),
                            subtitle: Text([
                              s.creditLine.en,
                              if (s.creditLine.vi.isNotEmpty) s.creditLine.vi,
                              if (s.url.isNotEmpty) s.url,
                            ].join('\n')),
                            isThreeLine: s.creditLine.vi.isNotEmpty || s.url.isNotEmpty,
                            trailing: staff.isAdmin ? const Icon(Icons.edit_outlined) : null,
                            onTap: staff.isAdmin
                                ? () => showDialog(context: context, builder: (_) => _SourceDialog(existing: s))
                                : null,
                          ),
                      ],
                    ),
            ),
          ),
          SectionCard(
            title: 'Imported packages',
            subtitle: 'Added with tool/content_package/import.mjs (see docs/content-package.md).',
            child: AsyncBody(
              value: packages,
              data: (list) => list.isEmpty
                  ? const Text('No packages imported yet.')
                  : Column(
                      children: [
                        for (final p in list)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text('${p.packageId}${p.version.isEmpty ? '' : ' · v${p.version}'}'),
                            subtitle: Text([
                              p.sourceName.isEmpty ? p.sourceId : p.sourceName,
                              _counts(p),
                              'languages ${p.languages.join(', ')}',
                              'imported ${formatDateTime(p.importedAt)}${p.published ? ' and published' : ' as drafts'}',
                            ].join(' · ')),
                            trailing: staff.isAdmin
                                ? TextButton(
                                    style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
                                    onPressed: () => _remove(context, ref, p),
                                    child: const Text('Remove'),
                                  )
                                : null,
                          ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _remove(BuildContext context, WidgetRef ref, ContentPackage p) async {
    final ok = await confirm(
      context,
      title: 'Remove package ${p.packageId}?',
      message: 'This deletes its ${_counts(p)} for everyone, including any edits made here. '
          'The source credit stays. This can\'t be undone.',
      action: 'Remove package',
      typeToConfirm: p.packageId,
    );
    if (!ok || !context.mounted) return;
    try {
      final r = await ref.read(sourcesRepositoryProvider).removePackage(p.packageId);
      if (context.mounted) {
        showDone(context, 'Removed ${r['articles']} articles, ${r['categories']} categories, '
            '${r['quizzes']} quizzes and ${r['images']} pictures.');
      }
    } catch (e) {
      if (context.mounted) showError(context, e);
    }
  }
}

String _plural(int n, String one, String many) => '$n ${n == 1 ? one : many}';

String _counts(ContentPackage p) => [
      _plural(p.counts['articles'] ?? 0, 'article', 'articles'),
      _plural(p.counts['categories'] ?? 0, 'category', 'categories'),
      _plural(p.counts['quizzes'] ?? 0, 'quiz', 'quizzes'),
      _plural(p.counts['images'] ?? 0, 'picture', 'pictures'),
    ].join(', ');

class _SourceDialog extends ConsumerStatefulWidget {
  const _SourceDialog({required this.existing});
  final ContentSourceDraft? existing;

  @override
  ConsumerState<_SourceDialog> createState() => _SourceDialogState();
}

class _SourceDialogState extends ConsumerState<_SourceDialog> {
  late ContentSourceDraft _s = widget.existing ?? const ContentSourceDraft(id: '');
  bool _busy = false;
  bool _idEdited = false;

  bool get _isNew => widget.existing == null;

  Future<void> _save() async {
    if (!docIdPattern.hasMatch(_s.id) || _s.name.enValue.isEmpty || _s.creditLine.enValue.isEmpty) {
      showError(context, 'Id, English name and English credit line are required.');
      return;
    }
    setState(() => _busy = true);
    try {
      await ref.read(sourcesRepositoryProvider).saveSource(_s, ref.read(currentStaffProvider), create: _isNew);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(_isNew ? 'New content source' : 'Edit content source'),
        content: SizedBox(
          width: 640,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LocalizedField(
                  label: 'Name',
                  value: _s.name,
                  requiredEn: true,
                  onChanged: (v) => setState(() {
                    _s = _s.copyWith(name: v);
                    if (_isNew && !_idEdited) _s = _s.copyWith(id: slugify(v.en));
                  }),
                ),
                if (_isNew) ...[
                  const SizedBox(height: 12),
                  SyncedTextField(
                    label: 'Id',
                    value: _s.id,
                    onChanged: (v) => setState(() {
                      _idEdited = true;
                      _s = _s.copyWith(id: v.trim());
                    }),
                  ),
                ],
                const SizedBox(height: 12),
                LocalizedField(
                  label: 'Credit line',
                  value: _s.creditLine,
                  requiredEn: true,
                  maxLines: 2,
                  helper: 'Exactly as the licence asks, e.g. "Text © 2026 Example Press".',
                  onChanged: (v) => setState(() => _s = _s.copyWith(creditLine: v)),
                ),
                const SizedBox(height: 12),
                SyncedTextField(
                  label: 'Website (shown as text)',
                  value: _s.url,
                  onChanged: (v) => setState(() => _s = _s.copyWith(url: v)),
                ),
                if (!_isNew)
                  const Padding(
                    padding: EdgeInsets.only(top: 12),
                    child: Text('Articles copy the credit line when they\'re saved. Changing it here updates About; '
                        're-save or re-import articles to update their credit.'),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: _busy ? null : _save, child: const Text('Save')),
        ],
      );
}
