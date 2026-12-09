import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/article.dart';

/// A run of text, optionally linked to a glossary term.
typedef GlossarySegment = ({String text, GlossaryTerm? term});

/// Splits [text] so the first whole-word, case-insensitive occurrence of each
/// glossary term becomes its own segment. Longer terms win over shorter ones
/// ("lava flow" before "lava"). Pure, so it's unit-tested directly.
List<GlossarySegment> splitByGlossary(String text, List<GlossaryTerm> glossary) {
  final terms = [
    for (final g in glossary)
      if (g.term.trim().isNotEmpty) g,
  ]..sort((a, b) => b.term.length.compareTo(a.term.length));
  if (terms.isEmpty || text.isEmpty) return [(text: text, term: null)];

  final byLower = {for (final t in terms) t.term.toLowerCase(): t};
  final pattern = RegExp(
    r'(?<![\p{L}\p{N}])(' +
        terms.map((t) => RegExp.escape(t.term)).join('|') +
        r')(?![\p{L}\p{N}])',
    caseSensitive: false,
    unicode: true,
  );

  final out = <GlossarySegment>[];
  final used = <String>{};
  var cursor = 0;
  for (final m in pattern.allMatches(text)) {
    final key = m.group(1)!.toLowerCase();
    if (!used.add(key)) continue; // first occurrence only
    if (m.start > cursor) out.add((text: text.substring(cursor, m.start), term: null));
    out.add((text: m.group(1)!, term: byLower[key]));
    cursor = m.end;
  }
  if (cursor < text.length) out.add((text: text.substring(cursor), term: null));
  return out;
}

/// Splits [segments] (which together spell the text) so [highlight] falls
/// on its own pieces, keeping each piece's glossary term. Pure; unit-tested.
List<({String text, GlossaryTerm? term, bool highlighted})> applyHighlight(
  List<GlossarySegment> segments,
  TextRange? highlight,
) {
  final out = <({String text, GlossaryTerm? term, bool highlighted})>[];
  var offset = 0;
  for (final s in segments) {
    final start = offset, end = offset + s.text.length;
    offset = end;
    if (highlight == null || highlight.end <= start || highlight.start >= end) {
      out.add((text: s.text, term: s.term, highlighted: false));
      continue;
    }
    final a = (highlight.start - start).clamp(0, s.text.length);
    final b = (highlight.end - start).clamp(0, s.text.length);
    if (a > 0) out.add((text: s.text.substring(0, a), term: s.term, highlighted: false));
    out.add((text: s.text.substring(a, b), term: s.term, highlighted: true));
    if (b < s.text.length) out.add((text: s.text.substring(b), term: s.term, highlighted: false));
  }
  return out;
}

/// Body text with tappable glossary words, and the word being read aloud
/// highlighted (read-along).
class GlossaryText extends StatefulWidget {
  const GlossaryText({
    super.key,
    required this.text,
    required this.glossary,
    required this.onTermTap,
    this.style,
    this.highlight,
  });

  final String text;
  final List<GlossaryTerm> glossary;
  final ValueChanged<GlossaryTerm> onTermTap;
  final TextStyle? style;

  /// The range being spoken, drawn with a marker colour.
  final TextRange? highlight;

  @override
  State<GlossaryText> createState() => _GlossaryTextState();
}

class _GlossaryTextState extends State<GlossaryText> {
  final _recognizers = <TapGestureRecognizer>[];

  void _disposeRecognizers() {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();
  }

  @override
  void dispose() {
    _disposeRecognizers();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _disposeRecognizers();
    final scheme = Theme.of(context).colorScheme;
    final linkStyle = TextStyle(
      color: scheme.primary,
      fontWeight: FontWeight.w600,
      decoration: TextDecoration.underline,
      decorationStyle: TextDecorationStyle.dotted,
      decorationColor: scheme.primary,
    );
    final marker = TextStyle(
      backgroundColor: scheme.tertiaryContainer,
      color: scheme.onTertiaryContainer,
    );
    final spans = <InlineSpan>[];
    final pieces = applyHighlight(splitByGlossary(widget.text, widget.glossary), widget.highlight);
    for (final s in pieces) {
      final term = s.term;
      final base = s.highlighted ? marker : null;
      if (term == null) {
        spans.add(TextSpan(text: s.text, style: base));
        continue;
      }
      final recognizer = TapGestureRecognizer()
        ..onTap = () => widget.onTermTap(term);
      _recognizers.add(recognizer);
      spans.add(TextSpan(
        text: s.text,
        style: base == null ? linkStyle : linkStyle.merge(base),
        recognizer: recognizer,
      ));
    }
    return Text.rich(TextSpan(style: widget.style, children: spans));
  }
}

/// Bottom sheet explaining a glossary word.
Future<void> showGlossarySheet(BuildContext context, GlossaryTerm term) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        final theme = Theme.of(context);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(term.term, style: theme.textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(term.definition, style: theme.textTheme.bodyLarge),
              ],
            ),
          ),
        );
      },
    );
