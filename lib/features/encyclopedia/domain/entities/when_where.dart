/// When an article's subject happened or lived (Timeline). Years are whole
/// numbers; negative means BCE. [label] is the editor's own wording
/// ("About 2560 BCE"), shown instead of the plain years when present.
class ArticleWhen {
  const ArticleWhen({required this.start, this.end, this.label});

  final int start;
  final int? end;
  final String? label;

  /// Null unless [json] has a whole-number `start` (and a later `end`, if any).
  static ArticleWhen? fromJson(Object? json) {
    if (json is! Map) return null;
    final start = json['start'];
    if (start is! num || start != start.roundToDouble()) return null;
    final end = json['end'];
    final label = json['label'];
    return ArticleWhen(
      start: start.toInt(),
      end: end is num && end >= start ? end.toInt() : null,
      label: label is String && label.trim().isNotEmpty ? label.trim() : null,
    );
  }

  /// "2560 BCE", "1969", "1450–1455"; [bce] is the local word for BCE.
  String years({required String bce}) {
    String year(int y) => y < 0 ? '${-y} $bce' : '$y';
    final e = end;
    if (e == null || e == start) return year(start);
    // "2560–2540 BCE" rather than repeating BCE on both ends.
    if (start < 0 && e < 0) return '${-start}–${-e} $bce';
    return '${year(start)}–${year(e)}';
  }

  String display({required String bce}) => label ?? years(bce: bce);

  @override
  bool operator ==(Object other) =>
      other is ArticleWhen && other.start == start && other.end == end && other.label == label;

  @override
  int get hashCode => Object.hash(start, end, label);
}

/// Where an article's subject is (Map). Degrees, WGS 84.
class ArticlePlace {
  const ArticlePlace({required this.lat, required this.lng, this.label});

  final double lat;
  final double lng;
  final String? label;

  /// Null unless [json] has `lat` in -90…90 and `lng` in -180…180.
  static ArticlePlace? fromJson(Object? json) {
    if (json is! Map) return null;
    final lat = json['lat'];
    final lng = json['lng'];
    if (lat is! num || lng is! num || lat.abs() > 90 || lng.abs() > 180) return null;
    final label = json['label'];
    return ArticlePlace(
      lat: lat.toDouble(),
      lng: lng.toDouble(),
      label: label is String && label.trim().isNotEmpty ? label.trim() : null,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ArticlePlace && other.lat == lat && other.lng == lng && other.label == label;

  @override
  int get hashCode => Object.hash(lat, lng, label);
}
