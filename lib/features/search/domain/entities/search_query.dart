/// Turns what a reader types — a topic ("volcanoes") or a question
/// ("Why do volcanoes erupt?") — into the keyword list matched against an
/// article's `searchTerms`.
///
/// Editors write `searchTerms` in lower-case singular form ("volcano",
/// "erupt", "eruption"), so queries are normalized the same way here.
class SearchQuery {
  const SearchQuery._(this.raw, this.terms);

  factory SearchQuery.parse(String raw) {
    final words = raw
        .toLowerCase()
        .replaceAll(_possessive, '') // "earth's" -> "earth", "what's" -> "what"
        .replaceAll(_apostrophes, '')
        .split(_nonWord)
        .where((w) => w.isNotEmpty && !_stopWords.contains(w))
        .map(singularize);
    // Keep first-seen order; cap to stay under Firestore's
    // array-contains-any limit with room to spare.
    final terms = <String>{...words}.take(maxTerms).toList(growable: false);
    return SearchQuery._(raw.trim(), terms);
  }

  static const maxTerms = 10;

  final String raw;
  final List<String> terms;

  bool get isEmpty => terms.isEmpty;

  bool get looksLikeQuestion {
    final lower = raw.toLowerCase();
    return lower.endsWith('?') ||
        _questionStarts.any((q) => lower.startsWith('$q '));
  }

  /// Small, predictable English singularizer. Deliberately conservative:
  /// a missed plural costs one search result; a wrong rule costs many.
  static String singularize(String word) {
    if (word.length <= 3) return word;
    if (word.endsWith('ss') || word.endsWith('us') || word.endsWith('is')) {
      return word;
    }
    if (word.endsWith('ies') && word.length > 4) {
      return '${word.substring(0, word.length - 3)}y';
    }
    if (word.endsWith('oes') ||
        word.endsWith('ches') ||
        word.endsWith('shes') ||
        word.endsWith('sses') ||
        word.endsWith('xes') ||
        word.endsWith('zes')) {
      return word.substring(0, word.length - 2);
    }
    if (word.endsWith('s')) return word.substring(0, word.length - 1);
    return word;
  }

  static final _possessive = RegExp(r"['’]s\b");
  static final _apostrophes = RegExp('[\'’]');
  static final _nonWord = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

  static const _questionStarts = {
    'why', 'how', 'what', 'who', 'where', 'when', 'which', 'do', 'does', //
    'did', 'can', 'is', 'are',
  };

  static const _stopWords = {
    'a', 'an', 'the', 'and', 'or', 'of', 'in', 'on', 'at', 'to', 'for', //
    'from', 'with', 'about', 'by', 'as', 'into', 'than', 'then', 'so',
    'why', 'how', 'what', 'who', 'whom', 'where', 'when', 'which',
    'do', 'does', 'did', 'done', 'doing', 'is', 'are', 'was', 'were', 'be',
    'been', 'being', 'am', 'can', 'could', 'will', 'would', 'should',
    'shall', 'may', 'might', 'must', 'has', 'have', 'had',
    'it', 'its', 'they', 'them', 'their', 'there', 'this', 'that', 'these',
    'those', 'i', 'me', 'my', 'you', 'your', 'we', 'our', 'he', 'she',
    'his', 'her', 'many', 'much', 'very', 'really', 'some', 'any',
    'tell', 'explain', 'happen', 'happens', 'make', 'makes', 'get', 'gets',
  };
}
