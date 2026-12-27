/// Turkish-locale aware text normalization, validation, and edit distance utils.
final RegExp _whitespaceOrHyphenRegex = RegExp(r'[\s\-]+');
final RegExp _validTurkishWordRegex = RegExp(r'^[ABCÇDEFGĞHIİJKLMNOÖPRSŞTUÜVYZ]+$');

/// Converts [input] to uppercase using Turkish locale rules (`i -> İ`, `ı -> I`).
String toTurkishUpper(String input) {
  if (input.isEmpty) return '';
  final buffer = StringBuffer();
  final normalizedCombined = input.replaceAll('I\u0307', 'İ');
  for (final rune in normalizedCombined.runes) {
    final ch = String.fromCharCode(rune);
    switch (ch) {
      case 'i':
        buffer.write('İ');
      case 'ı':
        buffer.write('I');
      case 'ç':
        buffer.write('Ç');
      case 'ğ':
        buffer.write('Ğ');
      case 'ö':
        buffer.write('Ö');
      case 'ş':
        buffer.write('Ş');
      case 'ü':
        buffer.write('Ü');
      case '\u0307':
        // Drop stray combining dot above after Turkish uppercase conversion.
        break;
      default:
        buffer.write(ch.toUpperCase());
    }
  }
  return buffer.toString();
}

/// Normalizes a database answer or submitted guess for comparison.
/// Strips spaces and hyphens, normalizes circumflex letters, and uppercases
/// using Turkish locale rules.
String normalizeAnswer(String input) {
  if (input.isEmpty) return '';
  final stripped = input
      .replaceAll(_whitespaceOrHyphenRegex, '')
      .replaceAll('â', 'a')
      .replaceAll('Â', 'A')
      .replaceAll('î', 'i')
      .replaceAll('Î', 'İ')
      .replaceAll('û', 'u')
      .replaceAll('Û', 'U');
  return toTurkishUpper(stripped);
}

/// Sanitizes live user input as the player types into the hexagon grid.
String sanitizeInput(String input) {
  if (input.isEmpty) return '';
  final stripped = input.replaceAll(_whitespaceOrHyphenRegex, '');
  return toTurkishUpper(stripped);
}

/// Returns `true` when [normalized] contains only uppercase Turkish letters.
bool isValidTurkishWord(String normalized) {
  if (normalized.isEmpty) return false;
  return _validTurkishWordRegex.hasMatch(normalized);
}

/// Capitalizes the first character of [input] using Turkish locale rules.
String capitalizeTurkish(String input) {
  final trimmed = input.trim();
  if (trimmed.isEmpty) return '';
  final runes = trimmed.runes.toList();
  final first = toTurkishUpper(String.fromCharCode(runes.first));
  if (runes.length == 1) return first;
  return '$first${String.fromCharCodes(runes.sublist(1))}';
}

/// Computes the Levenshtein edit distance between [a] and [b] using Unicode
/// scalar values (runes) so multibyte Turkish letters count as one character.
int levenshteinDistance(String a, String b) {
  final runesA = a.runes.toList();
  final runesB = b.runes.toList();
  final m = runesA.length;
  final n = runesB.length;

  if (m == 0) return n;
  if (n == 0) return m;

  final prev = List<int>.generate(n + 1, (j) => j);
  final curr = List<int>.filled(n + 1, 0);

  for (var i = 1; i <= m; i++) {
    curr[0] = i;
    for (var j = 1; j <= n; j++) {
      final cost = runesA[i - 1] == runesB[j - 1] ? 0 : 1;
      final deletion = prev[j] + 1;
      final insertion = curr[j - 1] + 1;
      final substitution = prev[j - 1] + cost;
      var best = deletion < insertion ? deletion : insertion;
      if (substitution < best) best = substitution;
      curr[j] = best;
    }
    for (var j = 0; j <= n; j++) {
      prev[j] = curr[j];
    }
  }

  return prev[n];
}
