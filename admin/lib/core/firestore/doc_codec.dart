// Firestore keeps English in the top-level fields and other languages under
// `i18n.<lang>` with the same shape (docs/content-package.md). These helpers
// read both halves into the portal's models and write them back.
import '../model/localized_text.dart';

/// Content languages besides English that the portal edits.
const translatedLanguages = ['vi'];

String str(Object? v) => v is String ? v : '';
int intOr(Object? v, int fallback) => v is num ? v.toInt() : fallback;
double doubleOr(Object? v, double fallback) => v is num ? v.toDouble() : fallback;

Map<String, dynamic> asMap(Object? v) =>
    v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};

List<Object?> asList(Object? v) => v is List ? v : const [];

List<String> asStrings(Object? v) => [for (final e in asList(v)) if (e is String) e];

/// `i18n.vi` of a document (or an empty map).
Map<String, dynamic> viOf(Map<String, dynamic> data) =>
    asMap(asMap(data['i18n'])['vi']);

/// Other languages under `i18n` the portal doesn't edit, kept as they are.
Map<String, dynamic> otherLanguages(Map<String, dynamic> data) =>
    asMap(data['i18n'])..removeWhere((k, _) => translatedLanguages.contains(k));

LocalizedText textAt(Map<String, dynamic> en, Map<String, dynamic> vi, String key) =>
    LocalizedText(en: str(en[key]), vi: str(vi[key]));

/// Pairs list items in English with the Vietnamese item at the same position.
List<(Map<String, dynamic>, Map<String, dynamic>)> pairs(Object? en, Object? vi) {
  final e = asList(en);
  final v = asList(vi);
  return [
    for (var i = 0; i < e.length; i++) (asMap(e[i]), i < v.length ? asMap(v[i]) : {}),
  ];
}

/// Removes what a translation overlay shouldn't carry: empty strings, nulls,
/// empty maps and lists. List items stay in place (as `{}`) so later items
/// keep their positions; trailing empty items are dropped.
Object? pruneOverlay(Object? v, {bool inList = false}) {
  if (v is String) return v.trim().isEmpty ? null : v.trim();
  if (v is Map) {
    final out = <String, dynamic>{};
    v.forEach((k, value) {
      final p = pruneOverlay(value);
      if (p != null) out[k as String] = p;
    });
    if (out.isEmpty) return inList ? <String, dynamic>{} : null;
    return out;
  }
  if (v is List) {
    final items = [for (final e in v) pruneOverlay(e, inList: true)];
    while (items.isNotEmpty && (items.last == null || (items.last is Map && (items.last as Map).isEmpty))) {
      items.removeLast();
    }
    return items.isEmpty ? null : items;
  }
  return v;
}

/// The `i18n` map to store: the Vietnamese overlay plus untouched languages.
Map<String, dynamic>? i18nField(Map<String, dynamic> viOverlay, Map<String, dynamic> others) {
  final vi = pruneOverlay(viOverlay);
  final out = <String, dynamic>{...others, 'vi': ?vi};
  return out.isEmpty ? null : out;
}

/// Drops nulls and empty strings from an English map (optional fields).
Map<String, dynamic> compact(Map<String, dynamic> m) =>
    m..removeWhere((_, v) => v == null || (v is String && v.trim().isEmpty));
