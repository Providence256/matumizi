/// Text as search compares it: lower case, without accents, trimmed.
/// "Épargne" and "epargne " both become "epargne".
String foldForSearch(String text) {
  final lower = text.trim().toLowerCase();
  final buffer = StringBuffer();
  for (final rune in lower.runes) {
    final char = String.fromCharCode(rune);
    buffer.write(_accents[char] ?? char);
  }
  return buffer.toString();
}

/// Whether [text] contains [query], ignoring case and accents. An empty
/// query matches everything.
bool matchesSearch(String text, String query) {
  final folded = foldForSearch(query);
  return folded.isEmpty || foldForSearch(text).contains(folded);
}

const _accents = {
  'à': 'a', 'á': 'a', 'â': 'a', 'ä': 'a', 'ã': 'a', 'å': 'a', //
  'ç': 'c',
  'è': 'e', 'é': 'e', 'ê': 'e', 'ë': 'e', //
  'ì': 'i', 'í': 'i', 'î': 'i', 'ï': 'i', //
  'ñ': 'n',
  'ò': 'o', 'ó': 'o', 'ô': 'o', 'ö': 'o', 'õ': 'o', //
  'ù': 'u', 'ú': 'u', 'û': 'u', 'ü': 'u', //
  'ý': 'y', 'ÿ': 'y',
  'œ': 'oe', 'æ': 'ae',
};
