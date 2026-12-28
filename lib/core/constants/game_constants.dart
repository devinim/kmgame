/// Core numeric and label constants for the Kelime Oyunu game rules.
class GameConstants {
  GameConstants._();

  static const int mainGameDurationSeconds = 240; // 4 minutes
  static const int answerDurationSeconds = 20;

  static const Duration correctTransitionDuration = Duration(seconds: 2);
  static const Duration failedTransitionDuration = Duration(seconds: 5);

  static const int pointsPerLetter = 100;

  static const int minLetterCount = 4;
  static const int maxLetterCount = 10;
  static const int questionsPerLetterCount = 2;
  static const int totalQuestions =
      (maxLetterCount - minLetterCount + 1) * questionsPerLetterCount; // 14

  static const int maxBonusHintsPerGame = 2;
  static const String defaultBonusHintLabel = 'Harf mi almıştık?';
  static const String repeatedBonusHintLabel = 'Bir harf daha mı almıştık?';
}
