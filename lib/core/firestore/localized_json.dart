/// Content documents keep English in their top-level fields and other
/// languages under `i18n.<lang>` with the same shape (see
/// docs/content-package.md). [localizedJson] overlays one language on the
/// English fields so models can be built with their normal `fromJson`.
///
/// Rules, so a half-translated document still reads well:
/// - a translated string replaces the English one only when it is non-empty;
/// - lists are matched by position (sections, key facts, glossary, labels,
///   quiz questions), and extra translated items are ignored;
/// - a list of plain strings (quiz options) is replaced only when it has the
///   same length, so answers never mix languages;
/// - fields that are not text (ids, numbers, URLs, positions) are never
///   taken from the overlay.
Map<String, dynamic> localizedJson(Map<String, dynamic> json, String language) {
  final i18n = json['i18n'];
  final base = Map<String, dynamic>.of(json)..remove('i18n');
  if (language == 'en' || i18n is! Map) return base;
  final overlay = i18n[language];
  if (overlay is! Map) return base;
  return _mergeMap(base, overlay);
}

/// String fields that hold ids, links or codes rather than reader-facing text.
const _nonTextKeys = {
  'id',
  'categoryId',
  'parentId',
  'status',
  'icon',
  'accent',
  'imageUrl',
  'url',
  'articleId',
  'sourceId',
  'packageId',
  'relatedIds',
  'connectionIds',
  'searchTerms',
  'coverUrl',
  'articleIds',
  'contentType',
  'type',
  'tone',
};

Map<String, dynamic> _mergeMap(Map<String, dynamic> base, Map overlay) {
  final out = Map<String, dynamic>.of(base);
  overlay.forEach((key, value) {
    if (key is! String || _nonTextKeys.contains(key) || !out.containsKey(key)) {
      return;
    }
    out[key] = _merge(out[key], value);
  });
  return out;
}

Object? _merge(Object? base, Object? overlay) {
  if (base is String) {
    return overlay is String && overlay.trim().isNotEmpty ? overlay : base;
  }
  if (base is Map && overlay is Map) {
    return _mergeMap(Map<String, dynamic>.from(base), overlay);
  }
  if (base is List && overlay is List) {
    final allStrings = base.every((e) => e is String);
    if (allStrings) {
      final complete =
          overlay.length == base.length &&
          overlay.every((e) => e is String && e.trim().isNotEmpty);
      return complete ? List<Object?>.of(overlay) : base;
    }
    return [
      for (var i = 0; i < base.length; i++)
        i < overlay.length ? _merge(base[i], overlay[i]) : base[i],
    ];
  }
  return base;
}

/// Whether an article document is fully written in [language]: title,
/// summary and every section's heading and text. English is always
/// complete. Articles are shown whole in one language; a half-translated
/// article is shown in English with a note, never mixed.
bool isArticleTranslated(Map<String, dynamic> json, String language) {
  if (language == 'en') return true;
  final i18n = json['i18n'];
  final overlay = i18n is Map ? i18n[language] : null;
  if (overlay is! Map) return false;
  bool filled(Object? v) => v is String && v.trim().isNotEmpty;
  if (!filled(overlay['title']) || !filled(overlay['summary'])) return false;
  final base = json['sections'];
  final translated = overlay['sections'];
  if (base is List && base.isNotEmpty) {
    if (translated is! List || translated.length < base.length) return false;
    for (var i = 0; i < base.length; i++) {
      final t = translated[i];
      if (t is! Map || !filled(t['heading']) || !filled(t['body'])) return false;
    }
  }
  return true;
}

/// Article JSON in [language] when it is fully translated; otherwise the
/// English text with `missingLanguage` set so the app can say so.
Map<String, dynamic> localizedArticleJson(Map<String, dynamic> json, String language) {
  if (isArticleTranslated(json, language)) return localizedJson(json, language);
  return {...localizedJson(json, 'en'), 'missingLanguage': language};
}
