import '../../core/utils/turkish_text.dart';

/// Represents a single word-game question loaded from SQLite.
class Question {
  const Question({
    required this.id,
    required this.letterCount,
    required this.wordCount,
    required this.question,
    required this.answer,
    this.origin,
    this.endsWithInfinitive = false,
    this.endsWithPreposition = false,
    this.extraHint,
  });

  final int id;
  final int letterCount;
  final int wordCount;
  final String question;
  final String answer;
  final String? origin;
  final bool endsWithInfinitive;
  final bool endsWithPreposition;
  final String? extraHint;

  /// Uppercase Turkish-normalized answer with spaces and hyphens removed.
  String get normalizedAnswer => normalizeAnswer(answer);

  /// Secondary clues displayed directly underneath the main question text.
  List<String> get hints {
    final result = <String>[];
    final trimmedExtra = extraHint?.trim() ?? '';
    final extraLower = trimmedExtra.toLowerCase();

    if (wordCount > 1 && !extraLower.contains('kelime')) {
      result.add('$wordCount kelime');
    }

    final trimmedOrigin = origin?.trim() ?? '';
    if (trimmedOrigin.isNotEmpty) {
      result.add('Köken: $trimmedOrigin');
    }

    if (endsWithInfinitive) {
      result.add('Mastar eki ile biter (-mak / -mek)');
    }

    if (endsWithPreposition) {
      result.add('Edat ile biter');
    }

    if (trimmedExtra.isNotEmpty) {
      result.add(capitalizeTurkish(trimmedExtra));
    }

    return result;
  }
}
