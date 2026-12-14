import 'package:flutter/foundation.dart';

/// What kind of thing an article is about. Specialised types share the
/// article model and add a badge, a subtitle line and search filtering.
enum ContentType {
  article('article'),
  person('person'),
  place('place'),
  event('event'),
  concept('concept'),
  organization('organization'),
  species('species');

  const ContentType(this.wire);
  final String wire;

  static ContentType fromWire(Object? wire) =>
      values.where((t) => t.wire == wire).firstOrNull ?? article;
}

/// A numbered pointer from a place in the text to an entry in the
/// article's sources. [offset] is in the text with the markers removed.
@immutable
class Citation {
  const Citation({required this.offset, required this.sourceIndex});

  final int offset;

  /// Index into `Article.sources`; the reader sees `sourceIndex + 1`.
  final int sourceIndex;

  @override
  bool operator ==(Object other) =>
      other is Citation && other.offset == offset && other.sourceIndex == sourceIndex;

  @override
  int get hashCode => Object.hash(offset, sourceIndex);

  @override
  String toString() => 'Citation($offset → ${sourceIndex + 1})';
}

/// Text with `[^sourceId]` markers taken out, and where they were.
typedef CitedText = ({String text, List<Citation> citations});

final _marker = RegExp(r'\s?\[\^([A-Za-z0-9_-]{1,40})\]');

/// Removes `[^id]` citation markers from [raw] and records each one that
/// names a source in [sourceIds] (in order). Unknown ids are dropped
/// silently in the app; the admin portal's checks report them.
CitedText parseCitations(String raw, List<String?> sourceIds) {
  if (!raw.contains('[^')) return (text: raw, citations: const []);
  final out = StringBuffer();
  final cites = <Citation>[];
  var cursor = 0;
  for (final m in _marker.allMatches(raw)) {
    out.write(raw.substring(cursor, m.start));
    cursor = m.end;
    final index = sourceIds.indexOf(m.group(1));
    if (index >= 0) cites.add(Citation(offset: out.length, sourceIndex: index));
  }
  out.write(raw.substring(cursor));
  return (text: out.toString(), citations: cites);
}

/// Callout colours and icons.
enum CalloutTone {
  info('info'),
  tip('tip'),
  warning('warning');

  const CalloutTone(this.wire);
  final String wire;

  static CalloutTone fromWire(Object? wire) =>
      values.where((t) => t.wire == wire).firstOrNull ?? info;
}

/// One structured block shown after a section's text. Unknown or malformed
/// blocks are skipped by [ArticleBlock.fromJson] (they fail safely; the
/// admin portal flags them before publishing).
@immutable
sealed class ArticleBlock {
  const ArticleBlock(this.id);

  /// Stable id within the article (`b1`, `quote-pyramid` …).
  final String id;

  static ArticleBlock? fromJson(Object? json) {
    if (json is! Map) return null;
    String s(Object? v) => v is String ? v.trim() : '';
    List<String> strings(Object? v) => [
      if (v is List)
        for (final e in v)
          if (s(e).isNotEmpty) s(e),
    ];
    final id = s(json['id']).isEmpty ? '' : s(json['id']);
    switch (json['type']) {
      case 'quote':
        final text = s(json['text']);
        return text.isEmpty ? null : QuoteBlock(id, text: text, attribution: s(json['attribution']));
      case 'list':
        final items = strings(json['items']);
        return items.isEmpty ? null : ListBlock(id, items: items, ordered: json['ordered'] == true);
      case 'callout':
        final text = s(json['text']);
        return text.isEmpty
            ? null
            : CalloutBlock(id, tone: CalloutTone.fromWire(json['tone']), title: s(json['title']), text: text);
      case 'infobox':
        final items = [
          if (json['items'] is List)
            for (final e in json['items'] as List)
              if (e is Map && s(e['label']).isNotEmpty && s(e['value']).isNotEmpty)
                (label: s(e['label']), value: s(e['value'])),
        ];
        return items.isEmpty ? null : InfoboxBlock(id, title: s(json['title']), items: items);
      case 'table':
        final columns = strings(json['columns']);
        // Rows are maps (`{cells: [...]}`): Firestore has no arrays in arrays.
        final rows = [
          if (json['rows'] is List)
            for (final r in json['rows'] as List)
              if (r is Map && r['cells'] is List && (r['cells'] as List).length == columns.length)
                [for (final c in r['cells'] as List) s(c)],
        ];
        return columns.isEmpty || rows.isEmpty
            ? null
            : TableBlock(id, caption: s(json['caption']), columns: columns, rows: rows);
      case 'timeline':
        final items = [
          if (json['items'] is List)
            for (final e in json['items'] as List)
              if (e is Map && s(e['date']).isNotEmpty && s(e['title']).isNotEmpty)
                (date: s(e['date']), title: s(e['title']), text: s(e['text'])),
        ];
        return items.isEmpty ? null : TimelineBlock(id, items: items);
      default:
        return null;
    }
  }
}

final class QuoteBlock extends ArticleBlock {
  const QuoteBlock(super.id, {required this.text, this.attribution = ''});
  final String text;
  final String attribution;
}

final class ListBlock extends ArticleBlock {
  const ListBlock(super.id, {required this.items, this.ordered = false});
  final List<String> items;
  final bool ordered;
}

final class CalloutBlock extends ArticleBlock {
  const CalloutBlock(super.id, {required this.tone, required this.text, this.title = ''});
  final CalloutTone tone;
  final String title;
  final String text;
}

final class InfoboxBlock extends ArticleBlock {
  const InfoboxBlock(super.id, {required this.items, this.title = ''});
  final String title;
  final List<({String label, String value})> items;
}

final class TableBlock extends ArticleBlock {
  const TableBlock(super.id, {required this.columns, required this.rows, this.caption = ''});
  final String caption;
  final List<String> columns;
  final List<List<String>> rows;
}

final class TimelineBlock extends ArticleBlock {
  const TimelineBlock(super.id, {required this.items});
  final List<({String date, String title, String text})> items;
}
