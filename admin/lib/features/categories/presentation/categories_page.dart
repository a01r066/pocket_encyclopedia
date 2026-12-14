import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/auth/staff.dart';
import '../../../core/model/display_language.dart';
import '../../../core/model/slug.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/localized_field.dart';
import '../data/categories_repository.dart';
import '../domain/category_draft.dart';

const _iconData = {
  'space': Icons.rocket_launch_outlined,
  'earth': Icons.public,
  'living_world': Icons.eco_outlined,
  'human_body': Icons.accessibility_new,
  'history': Icons.account_balance_outlined,
  'science': Icons.science_outlined,
  'culture': Icons.palette_outlined,
  'other': Icons.category_outlined,
};

Color _parse(String hex) {
  final v = int.tryParse(hex.replaceFirst('#', ''), radix: 16);
  if (v == null) return const Color(0xFF3D6B7D);
  return Color(hex.length <= 7 ? 0xFF000000 | v : v);
}

/// Subjects on the app's Explore tab, in display order. Admins edit; editors view.
class CategoriesPage extends ConsumerWidget {
  const CategoriesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final staff = ref.watch(currentStaffProvider);
    final categories = ref.watch(categoriesProvider);
    final lang = ref.watch(displayLanguageProvider);
    return PageFrame(
      title: 'Categories',
      subtitle: staff.isAdmin ? 'Drag to change the order on Explore.' : 'Only admins can change categories.',
      actions: [
        if (staff.isAdmin)
          FilledButton(
            onPressed: () => _edit(context, ref, null, categories.value ?? const []),
            child: const Text('New category'),
          ),
      ],
      child: AsyncBody(
        value: categories,
        data: (list) => Padding(
          padding: const EdgeInsets.fromLTRB(40, 0, 40, 40),
          child: Align(
            alignment: Alignment.topCenter,
            child: list.isEmpty
                ? const Text('No categories yet.')
                : Card(
                    clipBehavior: Clip.antiAlias,
                    child: ReorderableListView.builder(
                      shrinkWrap: true,
                      buildDefaultDragHandles: staff.isAdmin,
                      itemCount: list.length,
                      onReorderItem: (from, to) async {
                        final next = [...list];
                        final item = next.removeAt(from);
                        next.insert(to, item);
                        try {
                          await ref.read(categoriesRepositoryProvider).reorder(next, staff);
                        } catch (e) {
                          if (context.mounted) showError(context, e);
                        }
                      },
                      itemBuilder: (context, i) {
                        final c = list[i];
                        return ListTile(
                          key: ValueKey(c.id),
                          contentPadding: const EdgeInsets.fromLTRB(24, 8, 56, 8),
                          shape: i < list.length - 1
                              ? const Border(bottom: BorderSide(color: AdminColors.border))
                              : null,
                          leading: CircleAvatar(
                            backgroundColor: _parse(c.accent),
                            child: Icon(_iconData[c.icon], color: Colors.white),
                          ),
                          title: Text(
                            c.title.vi.isEmpty
                                ? c.title.en
                                : (lang == 'vi' ? '${c.title.vi} · ${c.title.en}' : '${c.title.en} · ${c.title.vi}'),
                          ),
                          subtitle: Text(
                            [
                              if (c.parentId != null)
                                'under ${list.where((p) => p.id == c.parentId).firstOrNull?.title.en ?? c.parentId}',
                              if (c.description.en.isNotEmpty) c.description.en,
                              c.id,
                              if (c.packageId != null) 'from ${c.packageId}',
                            ].join(' · '),
                          ),
                          onTap: staff.isAdmin ? () => _edit(context, ref, c, list) : null,
                        );
                      },
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Future<void> _edit(BuildContext context, WidgetRef ref, CategoryDraft? existing, List<CategoryDraft> all) =>
      showDialog(
        context: context,
        builder: (_) => _CategoryDialog(
          existing: existing,
          all: all,
          nextOrder: all.isEmpty ? 10 : all.map((c) => c.order).reduce((a, b) => a > b ? a : b) + 10,
        ),
      );
}

class _CategoryDialog extends ConsumerStatefulWidget {
  const _CategoryDialog({required this.existing, required this.all, required this.nextOrder});
  final CategoryDraft? existing;
  final List<CategoryDraft> all;
  final int nextOrder;

  @override
  ConsumerState<_CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends ConsumerState<_CategoryDialog> {
  late CategoryDraft _c = widget.existing ?? CategoryDraft(id: '', order: widget.nextOrder);
  bool _busy = false;
  bool _idEdited = false;

  bool get _isNew => widget.existing == null;

  Future<void> _save() async {
    if (!docIdPattern.hasMatch(_c.id) || _c.title.enValue.isEmpty) {
      showError(context, 'An id (a-z, 0-9, hyphens) and an English title are required.');
      return;
    }
    if (!RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(_c.accent)) {
      showError(context, 'Accent colour must look like #2F7FC1.');
      return;
    }
    if (parentProblem(_c, widget.all) case final problem?) {
      showError(context, problem);
      return;
    }
    setState(() => _busy = true);
    try {
      await ref.read(categoriesRepositoryProvider).save(_c, ref.read(currentStaffProvider), create: _isNew);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    final repo = ref.read(categoriesRepositoryProvider);
    final count = await repo.articleCount(_c.id);
    if (!mounted) return;
    if (count > 0) {
      showError(context, '$count article(s) still use this category. Move them first.');
      return;
    }
    if (widget.all.any((x) => x.parentId == _c.id)) {
      showError(context, 'Sub-subjects sit under this category. Move or delete them first.');
      return;
    }
    if (!await confirm(context, title: 'Delete "${_c.title.en}"?', message: 'No articles use it.')) return;
    try {
      await repo.delete(_c.id);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(_isNew ? 'New category' : 'Edit category'),
    content: SizedBox(
      width: 640,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LocalizedField(
              label: 'Title',
              value: _c.title,
              requiredEn: true,
              onChanged: (v) => setState(() {
                _c = _c.copyWith(title: v);
                if (_isNew && !_idEdited) _c = _c.copyWith(id: slugify(v.en));
              }),
            ),
            const SizedBox(height: 12),
            if (_isNew)
              SyncedTextField(
                label: 'Id',
                value: _c.id,
                onChanged: (v) => setState(() {
                  _idEdited = true;
                  _c = _c.copyWith(id: v.trim());
                }),
              ),
            if (_isNew) const SizedBox(height: 12),
            LocalizedField(
              label: 'Description',
              value: _c.description,
              maxLines: 3,
              onChanged: (v) => setState(() => _c = _c.copyWith(description: v)),
            ),
            const SizedBox(height: 12),
            Builder(builder: (context) {
              final hasChildren = widget.all.any((x) => x.parentId == _c.id && !_isNew);
              final parents = [
                for (final p in widget.all)
                  if (p.parentId == null && p.id != _c.id) p,
              ];
              return DropdownButtonFormField<String?>(
                isExpanded: true,
                initialValue: parents.any((p) => p.id == _c.parentId) ? _c.parentId : null,
                decoration: InputDecoration(
                  labelText: 'Sits under',
                  helperText: hasChildren
                      ? 'Has sub-subjects, so it stays at the top level.'
                      : 'Sub-subjects show as chips on their subject\'s page; its list includes their articles.',
                ),
                items: [
                  const DropdownMenuItem<String?>(value: null, child: Text('Top level (Explore grid)')),
                  for (final p in parents) DropdownMenuItem<String?>(value: p.id, child: Text(p.title.en)),
                ],
                onChanged: hasChildren ? null : (v) => setState(() => _c = _c.copyWith(parentId: v)),
              );
            }),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    initialValue: _c.icon,
                    decoration: const InputDecoration(labelText: 'Icon'),
                    items: [
                      for (final i in categoryIcons)
                        DropdownMenuItem(
                          value: i,
                          child: Row(children: [Icon(_iconData[i], size: 18), const SizedBox(width: 8), Text(i)]),
                        ),
                    ],
                    onChanged: (v) => setState(() => _c = _c.copyWith(icon: v ?? 'other')),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SyncedTextField(
                    label: 'Accent colour (#RRGGBB)',
                    value: _c.accent,
                    onChanged: (v) => setState(() => _c = _c.copyWith(accent: v.trim())),
                  ),
                ),
                const SizedBox(width: 12),
                CircleAvatar(
                  backgroundColor: _parse(_c.accent),
                  child: Icon(_iconData[_c.icon], color: Colors.white),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
    actions: [
      if (!_isNew)
        TextButton(
          style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
          onPressed: _busy ? null : _delete,
          child: const Text('Delete'),
        ),
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
      FilledButton(onPressed: _busy ? null : _save, child: const Text('Save')),
    ],
  );
}
