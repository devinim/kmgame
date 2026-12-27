import 'question.dart';

/// Possible outcomes for a single question inside a game session.
enum QuestionOutcome {
  correct,
  timeout,
  allLettersRevealed,
  mainTimeExpired,
}

/// Summary record for a completed question used on the Game Over screen.
class QuestionResult {
  const QuestionResult({
    required this.question,
    required this.isCorrect,
    required this.pointsDelta,
    required this.revealedLetterCount,
    required this.outcome,
  });

  final Question question;
  final bool isCorrect;
  final int pointsDelta;
  final int revealedLetterCount;
  final QuestionOutcome outcome;
}
