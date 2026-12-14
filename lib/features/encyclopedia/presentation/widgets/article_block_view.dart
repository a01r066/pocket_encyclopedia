import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../domain/entities/article.dart';

/// Renders one structured block. Every block is plain text in Flutter
/// widgets: no HTML, no links, nothing that runs.
class ArticleBlockView extends StatelessWidget {
  const ArticleBlockView({super.key, required this.block, this.accent});

  final ArticleBlock block;

  /// Category colour, used for timeline dots and infobox rules.
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.palette;
    final body = theme.textTheme.bodyLarge;
    final color = accent ?? scheme.primary;
    return Padding(
      padding: const EdgeInsets.only(top: Space.lg),
      child: switch (block) {
        QuoteBlock(:final text, :final attribution) => Container(
          padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.sm, Space.sm),
          decoration: BoxDecoration(border: Border(left: BorderSide(color: palette.gold, width: 3))),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '“$text”',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontFamily: FontFamilies.serif,
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.w400,
                  height: 1.5,
                ),
              ),
              if (attribution.isNotEmpty) ...[
                const SizedBox(height: Space.sm),
                Text('— $attribution', style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
              ],
            ],
          ),
        ),
        ListBlock(:final items, :final ordered) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, item) in items.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: Space.sm),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 28,
                      child: ordered
                          ? Text('${i + 1}.', style: body?.copyWith(fontWeight: FontWeight.w700, color: color))
                          : Padding(
                              padding: const EdgeInsets.only(top: 9, left: 4),
                              child: Container(
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                              ),
                            ),
                    ),
                    Expanded(child: Text(item, style: body)),
                  ],
                ),
              ),
          ],
        ),
        CalloutBlock(:final tone, :final title, :final text) => _Callout(tone: tone, title: title, text: text),
        InfoboxBlock(:final title, :final items) => Card(
          child: Padding(
            padding: const EdgeInsets.all(Space.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (title.isNotEmpty) ...[
                  Text(title, style: theme.textTheme.titleMedium?.copyWith(fontFamily: FontFamilies.serif)),
                  const SizedBox(height: Space.sm),
                ],
                for (final (i, item) in items.indexed) ...[
                  if (i > 0) Divider(color: palette.border, height: Space.lg),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(item.label,
                            style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
                      ),
                      const SizedBox(width: Space.md),
                      Expanded(
                        flex: 3,
                        child: Text(item.value, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        TableBlock(:final caption, :final columns, :final rows) => _Table(caption: caption, columns: columns, rows: rows),
        TimelineBlock(:final items) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, item) in items.indexed)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: 28,
                      child: Column(
                        children: [
                          const SizedBox(height: 6),
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                          ),
                          if (i < items.length - 1)
                            Expanded(child: Container(width: 2, color: color.withValues(alpha: 0.3))),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: Space.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.date,
                                style: theme.textTheme.labelLarge?.copyWith(color: palette.goldInk)),
                            Text(item.title, style: theme.textTheme.titleMedium),
                            if (item.text.isNotEmpty)
                              Text(item.text, style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      },
    );
  }
}

class _Callout extends StatelessWidget {
  const _Callout({required this.tone, required this.title, required this.text});
  final CalloutTone tone;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.palette;
    // Never colour alone: each tone has its own icon too.
    final (Color bg, Color fg, IconData icon) = switch (tone) {
      CalloutTone.info => (scheme.primaryContainer, scheme.onPrimaryContainer, Icons.info_outline),
      CalloutTone.tip => (palette.brandContainer, palette.onBrandContainer, Icons.lightbulb_outline),
      CalloutTone.warning => (scheme.errorContainer, scheme.onErrorContainer, Icons.warning_amber_rounded),
    };
    return Container(
      padding: const EdgeInsets.all(Space.lg),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(Radii.card)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: fg),
          const SizedBox(width: Space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title.isNotEmpty)
                  Text(title, style: theme.textTheme.titleSmall?.copyWith(color: fg, fontWeight: FontWeight.w700)),
                Text(text, style: theme.textTheme.bodyMedium?.copyWith(color: fg)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A small data table that scrolls sideways instead of squeezing columns.
class _Table extends StatelessWidget {
  const _Table({required this.caption, required this.columns, required this.rows});
  final String caption;
  final List<String> columns;
  final List<List<String>> rows;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;
    TableCell cell(String t, {bool head = false}) => TableCell(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.sm),
        child: Text(
          t,
          style: head
              ? theme.textTheme.labelLarge
              : theme.textTheme.bodyMedium,
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Table(
            defaultColumnWidth: const IntrinsicColumnWidth(),
            border: TableBorder(horizontalInside: BorderSide(color: palette.border)),
            children: [
              TableRow(
                decoration: BoxDecoration(color: theme.colorScheme.surfaceContainerLow),
                children: [for (final c in columns) cell(c, head: true)],
              ),
              for (final r in rows) TableRow(children: [for (final c in r) cell(c)]),
            ],
          ),
        ),
        if (caption.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: Space.xs),
            child: Text(caption, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ),
      ],
    );
  }
}

/// Short label and icon for a [ContentType] badge.
IconData contentTypeIcon(ContentType t) => switch (t) {
  ContentType.article => Icons.article_outlined,
  ContentType.person => Icons.person_outline,
  ContentType.place => Icons.place_outlined,
  ContentType.event => Icons.event_outlined,
  ContentType.concept => Icons.lightbulb_outline,
  ContentType.organization => Icons.groups_outlined,
  ContentType.species => Icons.pets_outlined,
};
