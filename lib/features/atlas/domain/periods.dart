import '../../encyclopedia/domain/entities/article.dart';

/// A stretch of time on the Timeline. [from]/[to] are years (negative is
/// BCE, both inclusive); null means open-ended.
class Period {
  const Period(this.from, this.to);
  final int? from;
  final int? to;

  bool contains(int year) => (from == null || year >= from!) && (to == null || year <= to!);

  /// "3000–2001 BCE", "1501–1800", "Before 3000 BCE", "2001–today".
  String label({required String bce, required String Function(String) before, required String Function(String) since}) {
    String y(int v) => v < 0 ? '${-v}' : '$v';
    final f = from;
    final t = to;
    if (f == null) return before('${y(t! + 1)} $bce');
    if (t == null) return since(y(f));
    if (f < 0 && t < 0) return '${y(f)}–${y(t)} $bce';
    return '${y(f)}–${y(t)}';
  }

  @override
  bool operator ==(Object other) => other is Period && other.from == from && other.to == to;

  @override
  int get hashCode => Object.hash(from, to);
}

/// Timeline sections: longer stretches far back, centuries recently.
const periods = [
  Period(null, -3001),
  Period(-3000, -2001),
  Period(-2000, -1001),
  Period(-1000, -1),
  Period(1, 500),
  Period(501, 1000),
  Period(1001, 1500),
  Period(1501, 1800),
  Period(1801, 1900),
  Period(1901, 2000),
  Period(2001, null),
];

Period periodOf(int year) => periods.firstWhere((p) => p.contains(year));

/// Dated articles grouped by period, oldest first; within a period by start
/// year, then title. Undated articles are left out.
List<(Period, List<Article>)> groupByPeriod(Iterable<Article> articles) {
  final dated = [
    for (final a in articles)
      if (a.when != null) a,
  ]..sort((a, b) {
      final c = a.when!.start.compareTo(b.when!.start);
      return c != 0 ? c : a.title.compareTo(b.title);
    });
  final out = <(Period, List<Article>)>[];
  for (final a in dated) {
    final p = periodOf(a.when!.start);
    if (out.isNotEmpty && out.last.$1 == p) {
      out.last.$2.add(a);
    } else {
      out.add((p, [a]));
    }
  }
  return out;
}
