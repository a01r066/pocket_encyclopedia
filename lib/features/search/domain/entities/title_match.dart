// Matching typed text against article titles for suggestions while the
// reader is still typing ("volc" → "Volcanoes"). Case and Vietnamese
// accents are ignored, so "nui lua" finds "Núi lửa".

const _from = 'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ';
const _to = 'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd';

/// Lower-case with Vietnamese accents removed.
String foldForMatch(String text) {
  final lower = text.toLowerCase();
  final out = StringBuffer();
  for (final rune in lower.runes) {
    final ch = String.fromCharCode(rune);
    final i = _from.indexOf(ch);
    out.write(i >= 0 ? _to[i] : ch);
  }
  return out.toString();
}

final _split = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

List<String> _words(String text) =>
    foldForMatch(text).split(_split).where((w) => w.isNotEmpty).toList();

/// True when every word typed starts some word of [title], so partial words
/// match as the reader types.
bool titleMatches(String title, String typed) {
  final want = _words(typed);
  if (want.isEmpty) return false;
  final have = _words(title);
  return want.every((w) => have.any((h) => h.startsWith(w)));
}
