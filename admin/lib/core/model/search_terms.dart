// Mirrors tool/content_package/lib.mjs `searchTerms` and the app's
// SearchQuery.parse, so stored terms match what readers type.
const _stopWords = {
  'a', 'an', 'the', 'and', 'or', 'of', 'in', 'on', 'at', 'to', 'for', 'from',
  'with', 'about', 'by', 'as', 'into', 'than', 'then', 'so', 'why', 'how',
  'what', 'who', 'whom', 'where', 'when', 'which', 'do', 'does', 'did', 'done',
  'doing', 'is', 'are', 'was', 'were', 'be', 'been', 'being', 'am', 'can',
  'could', 'will', 'would', 'should', 'shall', 'may', 'might', 'must', 'has',
  'have', 'had', 'it', 'its', 'they', 'them', 'their', 'there', 'this', 'that',
  'these', 'those', 'i', 'me', 'my', 'you', 'your', 'we', 'our', 'he', 'she',
  'his', 'her', 'many', 'much', 'very', 'really', 'some', 'any', 'tell',
  'explain', 'happen', 'happens', 'make', 'makes', 'get', 'gets',
};

final _possessive = RegExp(r"['’]s\b", unicode: true);
final _apostrophe = RegExp(r"['’]", unicode: true);
final _split = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

String singularize(String w) {
  if (w.length <= 3 || RegExp(r'(ss|us|is)$').hasMatch(w)) return w;
  if (w.endsWith('ies') && w.length > 4) return '${w.substring(0, w.length - 3)}y';
  if (RegExp(r'(oes|ches|shes|sses|xes|zes)$').hasMatch(w)) {
    return w.substring(0, w.length - 2);
  }
  if (w.endsWith('s')) return w.substring(0, w.length - 1);
  return w;
}

/// Lower-case, singular keywords from [texts], without stop words.
List<String> searchTermsFor(Iterable<String> texts) {
  final out = <String>{};
  for (final t in texts) {
    final cleaned = t.toLowerCase().replaceAll(_possessive, '').replaceAll(_apostrophe, '');
    for (final w in cleaned.split(_split)) {
      if (w.isNotEmpty && !_stopWords.contains(w)) out.add(singularize(w));
    }
  }
  return out.toList();
}
