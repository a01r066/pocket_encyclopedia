import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';

/// Renders the small Markdown subset used by the editorial pages in
/// assets/legal/: `#`/`##`/`###` headings, paragraphs, `- ` bullets and
/// `**bold**`. No links or HTML, so nothing in these files can run or
/// navigate.
class SimpleMarkdown extends StatelessWidget {
  const SimpleMarkdown(this.source, {super.key});

  final String source;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final children = <Widget>[];
    final paragraph = <String>[];

    void flush() {
      if (paragraph.isEmpty) return;
      children.add(Padding(
        padding: const EdgeInsets.only(bottom: Space.md),
        child: Text.rich(_inline(paragraph.join(' '), theme.textTheme.bodyLarge)),
      ));
      paragraph.clear();
    }

    for (final raw in source.split('\n')) {
      final line = raw.trimRight();
      if (line.trim().isEmpty) {
        flush();
      } else if (line.startsWith('### ')) {
        flush();
        children.add(_heading(line.substring(4), theme.textTheme.titleMedium));
      } else if (line.startsWith('## ')) {
        flush();
        children.add(_heading(line.substring(3), theme.textTheme.titleLarge, top: Space.lg));
      } else if (line.startsWith('# ')) {
        flush();
        children.add(_heading(line.substring(2), theme.textTheme.headlineSmall));
      } else if (line.startsWith('- ')) {
        flush();
        children.add(Padding(
          padding: const EdgeInsets.only(left: Space.xs, bottom: Space.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 10, right: Space.md),
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Expanded(child: Text.rich(_inline(line.substring(2), theme.textTheme.bodyLarge))),
            ],
          ),
        ));
      } else {
        paragraph.add(line.trim());
      }
    }
    flush();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: children);
  }

  Widget _heading(String text, TextStyle? style, {double top = Space.sm}) => Padding(
    padding: EdgeInsets.only(top: top, bottom: Space.sm),
    child: Semantics(header: true, child: Text(text, style: style)),
  );

  /// `**bold**` spans.
  static TextSpan _inline(String text, TextStyle? style) {
    final spans = <TextSpan>[];
    final parts = text.split('**');
    for (var i = 0; i < parts.length; i++) {
      if (parts[i].isEmpty) continue;
      spans.add(TextSpan(
        text: parts[i],
        style: i.isOdd ? const TextStyle(fontWeight: FontWeight.w700) : null,
      ));
    }
    return TextSpan(style: style, children: spans);
  }
}
