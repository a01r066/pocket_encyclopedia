import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/auth/staff.dart';
import '../../core/widgets/common.dart';
import 'media_repository.dart';

class MediaPage extends ConsumerWidget {
  const MediaPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final staff = ref.watch(currentStaffProvider);
    return PageFrame(
      title: 'Media library',
      subtitle: 'Pictures with their licence, credit and source, ready to use in articles. Only original or '
          'properly licensed pictures.',
      actions: [
        FilledButton.icon(
          onPressed: () => showDialog<void>(context: context, builder: (_) => const MediaDetailsDialog()),
          icon: const Icon(Icons.upload),
          label: const Text('Add picture'),
        ),
      ],
      child: AsyncBody(
        value: ref.watch(mediaListProvider),
        data: (items) => items.isEmpty
            ? const Center(child: Text('No pictures yet.'))
            : GridView.extent(
                padding: const EdgeInsets.fromLTRB(40, 0, 40, 40),
                maxCrossAxisExtent: 260,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 0.8,
                children: [
                  for (final m in items)
                    _MediaTile(
                      item: m,
                      onTap: () => showDialog<void>(
                        context: context,
                        builder: (_) => MediaDetailsDialog(item: m, canDelete: staff.isAdmin),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

class _MediaTile extends StatelessWidget {
  const _MediaTile({required this.item, required this.onTap});
  final MediaItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final problems = item.problems;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Image.network(item.url, fit: BoxFit.cover,
                  semanticLabel: item.alt,
                  errorBuilder: (_, _, _) => const Center(child: Icon(Icons.broken_image_outlined))),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 4),
                  problems.isEmpty
                      ? SoftPill(label: mediaLicences[item.licence] ?? item.licence)
                      : const SoftPill(label: 'Needs details', background: AdminColors.warningSoft, foreground: AdminColors.warning),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Adds a picture (when [item] is null) or edits its details.
class MediaDetailsDialog extends ConsumerStatefulWidget {
  const MediaDetailsDialog({super.key, this.item, this.canDelete = false});
  final MediaItem? item;
  final bool canDelete;

  @override
  ConsumerState<MediaDetailsDialog> createState() => _MediaDetailsDialogState();
}

class _MediaDetailsDialogState extends ConsumerState<MediaDetailsDialog> {
  late final _title = TextEditingController(text: widget.item?.title);
  late final _alt = TextEditingController(text: widget.item?.alt);
  late final _credit = TextEditingController(text: widget.item?.credit);
  late final _source = TextEditingController(text: widget.item?.sourceUrl);
  late String _licence = widget.item?.licence ?? 'original';
  PlatformFile? _file;
  List<int>? _bytes;
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_title, _alt, _credit, _source]) {
      c.dispose();
    }
    super.dispose();
  }

  List<String> get _problems => [
    if (widget.item == null && _bytes == null) 'Choose a picture file.',
    ...mediaProblems(title: _title.text, alt: _alt.text, credit: _credit.text, licence: _licence, sourceUrl: _source.text.trim()),
  ];

  Future<void> _choose() async {
    final files = await FilePicker.pickFiles(type: FileType.custom, allowedExtensions: mediaTypes.keys.toList());
    final f = files.firstOrNull;
    if (f == null) return;
    final bytes = await f.xFile.readAsBytes();
    if (!mounted) return;
    if (!mediaTypes.containsKey((f.extension ?? '').toLowerCase())) {
      showError(context, 'Use a PNG, JPEG or WebP picture.');
      return;
    }
    if (bytes.length > mediaMaxBytes) {
      showError(context, 'That picture is ${(bytes.length / 1024 / 1024).toStringAsFixed(1)} MB; the limit is 5 MB.');
      return;
    }
    setState(() {
      _file = f;
      _bytes = bytes;
      if (_title.text.isEmpty) _title.text = f.name.replaceAll(RegExp(r'\.[a-z]+$', caseSensitive: false), '');
    });
  }

  Future<void> _save() async {
    final staff = ref.read(currentStaffProvider);
    final repo = ref.read(mediaRepositoryProvider);
    setState(() => _busy = true);
    try {
      if (widget.item == null) {
        await repo.add(
          staff,
          data: Uint8List.fromList(_bytes!),
          fileName: _file!.name,
          contentType: mediaTypes[(_file!.extension ?? '').toLowerCase()]!,
          title: _title.text,
          alt: _alt.text,
          credit: _credit.text,
          licence: _licence,
          sourceUrl: _source.text,
        );
      } else {
        await repo.update(staff, widget.item!,
            title: _title.text, alt: _alt.text, credit: _credit.text, licence: _licence, sourceUrl: _source.text);
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final problems = _problems;
    final editing = widget.item != null;
    return AlertDialog(
      title: Text(editing ? 'Picture details' : 'Add a picture'),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (editing)
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 220),
                  child: Image.network(widget.item!.url, fit: BoxFit.contain),
                )
              else
                OutlinedButton.icon(
                  onPressed: _busy ? null : _choose,
                  icon: const Icon(Icons.image_outlined),
                  label: Text(_file?.name ?? 'Choose file (PNG, JPEG or WebP, up to 5 MB)'),
                ),
              const SizedBox(height: 16),
              TextField(controller: _title, decoration: const InputDecoration(labelText: 'Title'), onChanged: (_) => setState(() {})),
              const SizedBox(height: 12),
              TextField(
                controller: _alt,
                decoration: const InputDecoration(labelText: 'What the picture shows (alt text)'),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: mediaLicences.containsKey(_licence) ? _licence : null,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Licence'),
                items: [for (final e in mediaLicences.entries) DropdownMenuItem(value: e.key, child: Text(e.value))],
                onChanged: (v) => setState(() => _licence = v ?? _licence),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _credit,
                decoration: InputDecoration(
                  labelText: creditRequired.contains(_licence) ? 'Credit (required)' : 'Credit',
                  helperText: 'Shown under the picture, e.g. "Illustration: Jane Doe, CC BY 4.0".',
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _source,
                decoration: const InputDecoration(labelText: 'Where it came from (https link, optional)'),
                onChanged: (_) => setState(() {}),
              ),
              if (problems.isNotEmpty) ...[
                const SizedBox(height: 12),
                for (final p in problems) Text('• $p', style: const TextStyle(color: AdminColors.warning)),
              ],
            ],
          ),
        ),
      ),
      actions: [
        if (editing && widget.canDelete)
          TextButton(
            onPressed: _busy
                ? null
                : () async {
                    final ok = await confirm(context,
                        title: 'Remove from the library?',
                        message: 'Articles already using it keep the picture. This only removes the library entry.',
                        action: 'Remove');
                    if (!ok) return;
                    await ref.read(mediaRepositoryProvider).remove(widget.item!.id);
                    if (context.mounted) Navigator.pop(context);
                  },
            child: const Text('Remove'),
          ),
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: _busy || problems.isNotEmpty ? null : _save, child: Text(editing ? 'Save' : 'Upload')),
      ],
    );
  }
}

/// Lets an editor pick a ready-to-use picture from the library.
Future<MediaItem?> pickMedia(BuildContext context) => showDialog<MediaItem>(
  context: context,
  builder: (context) => Consumer(
    builder: (context, ref, _) => AlertDialog(
      title: const Text('Choose from the library'),
      content: SizedBox(
        width: 720,
        height: 480,
        child: AsyncBody(
          value: ref.watch(mediaListProvider),
          data: (items) {
            final ready = items.where((m) => m.problems.isEmpty).toList();
            if (ready.isEmpty) return const Center(child: Text('No pictures with complete details yet.'));
            return GridView.extent(
              maxCrossAxisExtent: 200,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.85,
              children: [
                for (final m in ready) _MediaTile(item: m, onTap: () => Navigator.pop(context, m)),
              ],
            );
          },
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel'))],
    ),
  ),
);
