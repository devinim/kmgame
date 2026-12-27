/// High-level lifecycle phases of a single Kelime Oyunu session.
enum GamePhase {
  loading,
  reading,
  answering,
  questionCorrect,
  questionFailed,
  gameOver,
  error,
}

/// Visual color status for the hexagon letter tiles.
enum HexagonStatus {
  neutral,
  correct,
  wrong,
  revealed,
}

/// Semantic tone for the in-game feedback banner.
enum FeedbackTone {
  info,
  success,
  error,
  warning,
}

/// Transient feedback banner displayed during or after an attempt.
class FeedbackMessage {
  const FeedbackMessage({
    required this.text,
    required this.tone,
  });

  final String text;
  final FeedbackTone tone;
}
