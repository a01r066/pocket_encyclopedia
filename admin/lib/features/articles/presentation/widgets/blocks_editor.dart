import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/localized_field.dart';
import '../../data/block_codec.dart';
import '../../domain/article_draft.dart';

/// Edits a section's blocks: pick a type, then fill in its fields. Lists,
/// infoboxes, tables and timelines take one item per line.
class BlocksEditor extends StatelessWidget {
  const BlocksEditor({
    super.key,
    required this.blocks,
    required this.onChanged,
    required this.idPrefix,
    this.enabled = true,
  });

  final List<BlockDraft> blocks;
  final ValueChanged<List<BlockDraft>> onChanged;

  /// New blocks get ids like `s2-b3`, unique within the article.
  final String idPrefix;
  final bool enabled;

  static const _linesHelp = {
    'list': 'One item per line.',
    'infobox': 'One fact per line as "Label: value".',
    'table': 'First line: column names separated by |. Then one row per line, same number of | cells.',
    'timeline': 'One event per line as "date | title | text (optional)".',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Blocks after the text (${blocks.length})',
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: 4),
          Text(
            'Quotes, lists, tables, callouts, infoboxes and timelines. Plain text only.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          ListEditor<BlockDraft>(
            items: blocks,
            enabled: enabled,
            addLabel: 'Add block',
            itemTitle: (i) =>
                'Block ${i + 1} · ${blockTypes[blocks[i].type] ?? blocks[i].type}',
            create: () => BlockDraft(id: _nextId()),
            onChanged: onChanged,
            itemBuilder: (context, i, b, update) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    SizedBox(
                      width: 200,
                      child: DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: blockTypes.containsKey(b.type)
                            ? b.type
                            : null,
                        decoration: const InputDecoration(labelText: 'Type'),
                        items: [
                          for (final MapEntry(:key, :value)
                              in blockTypes.entries)
                            DropdownMenuItem(value: key, child: Text(value)),
                        ],
                        onChanged: enabled
                            ? (v) => update(b.copyWith(type: v ?? b.type))
                            : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    if (b.type == 'callout')
                      SizedBox(
                        width: 160,
                        child: DropdownButtonFormField<String>(
                          isExpanded: true,
                          initialValue: b.tone,
                          decoration: const InputDecoration(labelText: 'Tone'),
                          items: const [
                            DropdownMenuItem(
                              value: 'info',
                              child: Text('Info'),
                            ),
                            DropdownMenuItem(value: 'tip', child: Text('Tip')),
                            DropdownMenuItem(
                              value: 'warning',
                              child: Text('Careful'),
                            ),
                          ],
                          onChanged: enabled
                              ? (v) => update(b.copyWith(tone: v ?? 'info'))
                              : null,
                        ),
                      ),
                    if (b.type == 'list')
                      Expanded(
                        child: CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Numbered'),
                          value: b.ordered,
                          onChanged: enabled
                              ? (v) => update(b.copyWith(ordered: v ?? false))
                              : null,
                        ),
                      ),
                    const Spacer(),
                    Text('id: ${b.id}', style: theme.textTheme.bodySmall),
                  ],
                ),
                const SizedBox(height: 8),
                if (b.type == 'callout' ||
                    b.type == 'infobox' ||
                    b.type == 'table') ...[
                  LocalizedField(
                    label: b.type == 'table'
                        ? 'Caption (optional)'
                        : 'Title (optional)',
                    value: b.title,
                    enabled: enabled,
                    onChanged: (v) => update(b.copyWith(title: v)),
                  ),
                  const SizedBox(height: 8),
                ],
                if (b.type == 'quote' || b.type == 'callout') ...[
                  LocalizedField(
                    label: b.type == 'quote' ? 'Quotation' : 'Text',
                    value: b.text,
                    maxLines: 4,
                    requiredEn: true,
                    enabled: enabled,
                    onChanged: (v) => update(b.copyWith(text: v)),
                  ),
                  if (b.type == 'quote') ...[
                    const SizedBox(height: 8),
                    LocalizedField(
                      label: 'Who said it, and where',
                      value: b.attribution,
                      enabled: enabled,
                      onChanged: (v) => update(b.copyWith(attribution: v)),
                    ),
                  ],
                ],
                if (_linesHelp.containsKey(b.type))
                  LocalizedField(
                    label: 'Items',
                    value: b.lines,
                    maxLines: 8,
                    requiredEn: true,
                    enabled: enabled,
                    helper: _linesHelp[b.type],
                    onChanged: (v) => update(b.copyWith(lines: v)),
                  ),
                for (final p in BlockCodec.problems(b, 'en'))
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '• This block $p.',
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _nextId() {
    final used = {for (final b in blocks) b.id};
    var n = blocks.length + 1;
    while (used.contains('$idPrefix-b$n')) {
      n++;
    }
    return '$idPrefix-b$n';
  }
}
