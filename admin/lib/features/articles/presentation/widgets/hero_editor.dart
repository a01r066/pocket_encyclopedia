import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/localized_field.dart';
import '../../../media/media_page.dart';
import '../../data/articles_repository.dart';
import '../../domain/article_draft.dart';

const _maxBytes = 5 * 1024 * 1024;
const _types = {'png': 'image/png', 'jpg': 'image/jpeg', 'jpeg': 'image/jpeg', 'webp': 'image/webp'};

/// The article's main picture: upload, description, credit, and tappable
/// labels placed by clicking on the picture.
class HeroEditor extends ConsumerStatefulWidget {
  const HeroEditor({super.key, required this.docId, required this.hero, required this.onChanged, this.enabled = true});

  final String docId;
  final HeroDraft hero;
  final ValueChanged<HeroDraft> onChanged;
  final bool enabled;

  @override
  ConsumerState<HeroEditor> createState() => _HeroEditorState();
}

class _HeroEditorState extends ConsumerState<HeroEditor> {
  int? _placing;
  bool _uploading = false;

  HeroDraft get _hero => widget.hero;

  Future<void> _upload() async {
    if (widget.docId.isEmpty) {
      showError(context, 'Set the article id before adding a picture.');
      return;
    }
    final files = await FilePicker.pickFiles(type: FileType.custom, allowedExtensions: _types.keys.toList());
    final file = files.firstOrNull;
    if (file == null) return;
    final ext = (file.extension ?? '').toLowerCase();
    final bytes = await file.xFile.readAsBytes();
    if (!mounted) return;
    if (!_types.containsKey(ext)) {
      showError(context, 'Use a PNG, JPEG or WebP picture.');
      return;
    }
    if (bytes.length > _maxBytes) {
      showError(context, 'That picture is ${(bytes.length / 1024 / 1024).toStringAsFixed(1)} MB; the limit is 5 MB.');
      return;
    }
    setState(() => _uploading = true);
    try {
      final url = await ref.read(articlesRepositoryProvider).uploadImage(
            docId: widget.docId,
            bytes: bytes,
            fileName: file.name,
            contentType: _types[ext]!,
          );
      widget.onChanged(_hero.copyWith(imageUrl: url));
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  /// Uses a library picture, filling in its description and credit where
  /// the article has none yet.
  Future<void> _fromLibrary() async {
    final m = await pickMedia(context);
    if (m == null) return;
    widget.onChanged(_hero.copyWith(
      imageUrl: m.url,
      altText: _hero.altText.en.trim().isEmpty ? _hero.altText.copyWith(en: m.alt) : _hero.altText,
      credit: _hero.credit.en.trim().isEmpty && m.credit.isNotEmpty ? _hero.credit.copyWith(en: m.credit) : _hero.credit,
    ));
  }

  void _updateLabel(int i, LabelDraft l) =>
      widget.onChanged(_hero.copyWith(labels: [..._hero.labels]..[i] = l));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final url = _hero.imageUrl ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            OutlinedButton.icon(
              onPressed: widget.enabled && !_uploading ? _upload : null,
              icon: _uploading
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.upload),
              label: Text(url.isEmpty ? 'Upload picture' : 'Replace picture'),
            ),
            OutlinedButton.icon(
              onPressed: widget.enabled && !_uploading ? _fromLibrary : null,
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('Choose from library'),
            ),
            if (url.isNotEmpty)
              TextButton(
                onPressed: widget.enabled ? () => widget.onChanged(_hero.copyWith(imageUrl: null)) : null,
                child: const Text('Remove picture'),
              ),
            Text('PNG, JPEG or WebP, up to 5 MB. Original or licensed artwork only.',
                style: theme.textTheme.bodySmall),
          ],
        ),
        const SizedBox(height: 12),
        if (url.isNotEmpty) ...[
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 420),
            child: Center(child: _Preview(url: url, labels: _hero.labels, placing: _placing, onPlace: (x, y) {
              final i = _placing;
              if (i == null || !widget.enabled) return;
              _updateLabel(i, _hero.labels[i].copyWith(x: x, y: y));
              setState(() => _placing = null);
            })),
          ),
          if (_placing != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('Click on the picture to place label ${_placing! + 1}.',
                  style: TextStyle(color: theme.colorScheme.primary)),
            ),
          const SizedBox(height: 12),
        ],
        LocalizedField(
          label: 'Picture description (alt text)',
          value: _hero.altText,
          enabled: widget.enabled,
          helper: 'What the picture shows, read aloud by screen readers.',
          onChanged: (v) => widget.onChanged(_hero.copyWith(altText: v)),
        ),
        const SizedBox(height: 12),
        LocalizedField(
          label: 'Picture credit',
          value: _hero.credit,
          enabled: widget.enabled,
          onChanged: (v) => widget.onChanged(_hero.copyWith(credit: v)),
        ),
        const SizedBox(height: 16),
        Text('Labels on the picture', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        ListEditor<LabelDraft>(
          items: _hero.labels,
          enabled: widget.enabled,
          addLabel: 'Add label',
          itemTitle: (i) => 'Label ${i + 1}',
          create: () => const LabelDraft(),
          onChanged: (labels) {
            setState(() => _placing = null);
            widget.onChanged(_hero.copyWith(labels: labels));
          },
          itemBuilder: (context, i, l, update) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LocalizedField(
                label: 'Label',
                value: l.text,
                enabled: widget.enabled,
                requiredEn: true,
                onChanged: (v) => update(l.copyWith(text: v)),
              ),
              const SizedBox(height: 8),
              LocalizedField(
                label: 'More detail (shown when tapped)',
                value: l.detail,
                enabled: widget.enabled,
                maxLines: 3,
                onChanged: (v) => update(l.copyWith(detail: v)),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Text('Position ${(l.x * 100).round()}% across, ${(l.y * 100).round()}% down'),
                  const SizedBox(width: 12),
                  if (url.isNotEmpty)
                    TextButton.icon(
                      onPressed: widget.enabled ? () => setState(() => _placing = i) : null,
                      icon: const Icon(Icons.ads_click, size: 18),
                      label: Text(_placing == i ? 'Click the picture…' : 'Place on picture'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview({required this.url, required this.labels, required this.placing, required this.onPlace});

  final String url;
  final List<LabelDraft> labels;
  final int? placing;
  final void Function(double x, double y) onPlace;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Stack(
      children: [
        Image.network(
          url,
          fit: BoxFit.contain,
          // Falls back to an <img> element if the bucket has no CORS policy.
          webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
          errorBuilder: (_, _, _) => const SizedBox(height: 120, child: Center(child: Text('Can\'t load the picture'))),
        ),
        Positioned.fill(
          child: LayoutBuilder(
            builder: (context, box) => MouseRegion(
              cursor: placing == null ? MouseCursor.defer : SystemMouseCursors.precise,
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTapDown: (d) => onPlace(
                  (d.localPosition.dx / box.maxWidth).clamp(0.0, 1.0),
                  (d.localPosition.dy / box.maxHeight).clamp(0.0, 1.0),
                ),
                child: Stack(
                  children: [
                    for (final (i, l) in labels.indexed)
                      Positioned(
                        left: l.x * box.maxWidth - 14,
                        top: l.y * box.maxHeight - 14,
                        child: Tooltip(
                          message: l.text.en,
                          child: CircleAvatar(
                            radius: 14,
                            backgroundColor: placing == i ? scheme.tertiary : scheme.primary,
                            child: Text('${i + 1}', style: TextStyle(color: scheme.onPrimary, fontSize: 12)),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
