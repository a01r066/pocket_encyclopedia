import '../../../core/model/localized_text.dart';
import '../domain/article_draft.dart';

/// Converts [BlockDraft]s to the block JSON the app reads, per language, and
/// back. Line formats (one item per line):
/// - list: the item;
/// - infobox: `Label: value`;
/// - table: first line `Column | Column`, then `cell | cell` per row
///   (stored as `rows: [{cells: [...]}]`);
/// - timeline: `date | title | text (optional)`.
abstract final class BlockCodec {
  static List<String> _lines(String text) =>
      [for (final l in text.split('\n')) if (l.trim().isNotEmpty) l.trim()];

  static List<String> _cells(String line) => [for (final c in line.split('|')) c.trim()];

  /// The block in one language: everything for English (top-level), text
  /// fields only for a translation overlay.
  static Map<String, dynamic>? toJson(BlockDraft b, String lang) {
    final en = lang == 'en';
    String t(LocalizedText x) => x.of(lang).trim();
    final lines = _lines(b.lines.of(lang));
    final out = <String, dynamic>{
      if (en) 'id': b.id,
      if (en) 'type': b.type,
    };
    switch (b.type) {
      case 'quote':
        out['text'] = t(b.text);
        out['attribution'] = t(b.attribution);
      case 'callout':
        if (en) out['tone'] = b.tone;
        out['title'] = t(b.title);
        out['text'] = t(b.text);
      case 'list':
        if (en) out['ordered'] = b.ordered;
        out['items'] = lines;
      case 'infobox':
        out['title'] = t(b.title);
        out['items'] = [
          for (final l in lines)
            if (l.indexOf(':') case final i when i > 0)
              {'label': l.substring(0, i).trim(), 'value': l.substring(i + 1).trim()},
        ];
      case 'table':
        out['caption'] = t(b.title);
        out['columns'] = lines.isEmpty ? <String>[] : _cells(lines.first);
        // Maps, not nested lists: Firestore can't store arrays in arrays.
        out['rows'] = [for (final l in lines.skip(1)) {'cells': _cells(l)}];
      case 'timeline':
        out['items'] = [
          for (final l in lines)
            if (_cells(l) case final c when c.length >= 2)
              {'date': c[0], 'title': c[1], 'text': c.length > 2 ? c.sublist(2).join(' | ') : ''},
        ];
      default:
        return null;
    }
    return out;
  }

  static String _str(Object? v) => v is String ? v : '';

  static String _linesOf(Map b) {
    final type = b['type'];
    final items = b['items'];
    switch (type) {
      case 'list':
        return [if (items is List) for (final i in items) _str(i)].join('\n');
      case 'infobox':
        return [
          if (items is List)
            for (final i in items)
              if (i is Map) '${_str(i['label'])}: ${_str(i['value'])}',
        ].join('\n');
      case 'table':
        final cols = b['columns'], rows = b['rows'];
        return [
          if (cols is List) cols.map(_str).join(' | '),
          if (rows is List)
            for (final r in rows)
              if (r is Map && r['cells'] is List) (r['cells'] as List).map(_str).join(' | '),
        ].join('\n');
      case 'timeline':
        return [
          if (items is List)
            for (final i in items)
              if (i is Map)
                [_str(i['date']), _str(i['title']), if (_str(i['text']).isNotEmpty) _str(i['text'])].join(' | '),
        ].join('\n');
      default:
        return '';
    }
  }

  /// A block from its English JSON and the matching Vietnamese overlay
  /// (which carries only text, so the type comes from English).
  static BlockDraft fromJson(Map en, Map vi) {
    final viTyped = {...vi, 'type': en['type']};
    LocalizedText both(String key) => LocalizedText(en: _str(en[key]), vi: _str(vi[key]));
    final isTable = en['type'] == 'table';
    return BlockDraft(
      id: _str(en['id']),
      type: _str(en['type']),
      tone: _str(en['tone']).isEmpty ? 'info' : _str(en['tone']),
      ordered: en['ordered'] == true,
      title: isTable ? both('caption') : both('title'),
      text: both('text'),
      attribution: both('attribution'),
      lines: LocalizedText(en: _linesOf(en), vi: _linesOf(viTyped)),
    );
  }

  /// Problems with a block in [lang] that would stop it showing in the app.
  static List<String> problems(BlockDraft b, String lang) {
    final lines = _lines(b.lines.of(lang));
    final out = <String>[];
    switch (b.type) {
      case 'quote' || 'callout':
        if (b.text.of(lang).trim().isEmpty) out.add('has no text');
      case 'list':
        if (lines.isEmpty) out.add('has no items');
      case 'infobox':
        if (lines.isEmpty) out.add('has no items');
        for (final l in lines) {
          if (l.indexOf(':') <= 0) out.add('line "$l" needs "Label: value"');
        }
      case 'table':
        if (lines.length < 2) out.add('needs a header line and at least one row');
        final n = lines.isEmpty ? 0 : _cells(lines.first).length;
        for (final l in lines.skip(1)) {
          if (_cells(l).length != n) out.add('row "$l" has ${_cells(l).length} cells, not $n');
        }
      case 'timeline':
        if (lines.isEmpty) out.add('has no items');
        for (final l in lines) {
          if (_cells(l).length < 2) out.add('line "$l" needs "date | title"');
        }
      default:
        out.add('has an unknown type "${b.type}"');
    }
    return out;
  }

  /// Whether the block has any Vietnamese text.
  static bool missingVi(BlockDraft b) => switch (b.type) {
    'quote' || 'callout' => b.text.missingVi,
    _ => b.lines.missingVi,
  };
}
