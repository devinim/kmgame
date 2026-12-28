import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../core/constants/error_messages.dart';
import '../../core/constants/game_constants.dart';
import '../../core/utils/turkish_text.dart';
import '../../domain/entities/game_state.dart';
import '../../domain/entities/question.dart';
import '../../domain/entities/question_result.dart';
import '../../domain/repositories/question_repository.dart';

/// Holds and coordinates all state, timers, scoring, and hint rules for a
/// single Kelime Oyunu session.
class GameController extends ChangeNotifier {
  GameController({
    required QuestionRepository repository,
    Random? random,
    Duration correctTransitionDuration =
        GameConstants.correctTransitionDuration,
    Duration failedTransitionDuration = GameConstants.failedTransitionDuration,
  })  : _repository = repository,
        _random = random ?? Random(),
        _correctTransitionDuration = correctTransitionDuration,
        _failedTransitionDuration = failedTransitionDuration;

  final QuestionRepository _repository;
  final Random _random;
  final Duration _correctTransitionDuration;
  final Duration _failedTransitionDuration;

  Timer? _mainTimer;
  Timer? _answerTimer;
  Timer? _transitionTimer;
  bool _disposed = false;

  GamePhase _phase = GamePhase.loading;
  List<Question> _questions = const [];
  int _currentIndex = 0;

  int _mainSecondsRemaining = GameConstants.mainGameDurationSeconds;
  int _answerSecondsRemaining = GameConstants.answerDurationSeconds;

  int _score = 0;
  final Set<int> _revealedIndices = <int>{};
  String _userInput = '';
  HexagonStatus _hexagonStatus = HexagonStatus.neutral;
  FeedbackMessage? _feedback;
  QuestionOutcome? _lastOutcome;
  int? _lastPointsDelta;

  int _bonusHintsRemaining = GameConstants.maxBonusHintsPerGame;
  bool _usedBonusHintInCurrentQuestion = false;

  final List<QuestionResult> _results = <QuestionResult>[];
  String? _errorMessage;
  int? _totalQuestionCount;

  // --- Read-only state getters ---

  GamePhase get phase => _phase;
  List<Question> get questions => List.unmodifiable(_questions);
  int get currentIndex => _currentIndex;
  int get totalQuestions => _questions.length;

  Question? get currentQuestion {
    if (_questions.isEmpty || _currentIndex < 0 || _currentIndex >= _questions.length) {
      return null;
    }
    return _questions[_currentIndex];
  }

  int get mainSecondsRemaining => _mainSecondsRemaining;
  int get answerSecondsRemaining => _answerSecondsRemaining;
  bool get isMainTimerPaused => _phase != GamePhase.reading;

  int get score => _score;
  Set<int> get revealedIndices => Set.unmodifiable(_revealedIndices);
  String get userInput => _userInput;
  HexagonStatus get hexagonStatus => _hexagonStatus;
  FeedbackMessage? get feedback => _feedback;
  QuestionOutcome? get lastOutcome => _lastOutcome;
  int? get lastPointsDelta => _lastPointsDelta;

  int get bonusHintsRemaining => _bonusHintsRemaining;
  bool get usedBonusHintInCurrentQuestion => _usedBonusHintInCurrentQuestion;

  List<QuestionResult> get results => List.unmodifiable(_results);
  String? get errorMessage => _errorMessage;
  int? get totalQuestionCount => _totalQuestionCount;

  /// Loads and caches the total count of playable questions in the database.
  Future<int> loadTotalQuestionCount() async {
    final cached = _totalQuestionCount;
    if (cached != null) return cached;
    try {
      final count = await _repository.fetchTotalQuestionCount();
      if (_disposed) return count;
      _totalQuestionCount = count;
      _safeNotify();
      return count;
    } catch (_) {
      return 0;
    }
  }

  int get unrevealedCount {
    final q = currentQuestion;
    if (q == null) return 0;
    final remaining = q.letterCount - _revealedIndices.length;
    return remaining < 0 ? 0 : remaining;
  }

  /// Sorted 0-based slot indices that have not been revealed by hints yet.
  List<int> get unrevealedIndices {
    final q = currentQuestion;
    if (q == null) return const [];
    final indices = <int>[];
    for (var i = 0; i < q.letterCount; i++) {
      if (!_revealedIndices.contains(i)) {
        indices.add(i);
      }
    }
    return indices;
  }

  /// Characters to display in each hexagon box. Revealed indices always hold
  /// their locked answer letter; user input fills only unrevealed boxes in
  /// left-to-right order during answering mode.
  List<String> get displayLetters {
    final q = currentQuestion;
    if (q == null) return const [];

    final answerRunes = q.normalizedAnswer.runes.toList();
    final inputRunes = _userInput.runes.toList();
    final result = List<String>.filled(q.letterCount, '');

    var inputCursor = 0;
    for (var i = 0; i < q.letterCount; i++) {
      if (_revealedIndices.contains(i)) {
        result[i] =
            i < answerRunes.length ? String.fromCharCode(answerRunes[i]) : '';
      } else if (_phase == GamePhase.answering &&
          inputCursor < inputRunes.length) {
        result[i] = String.fromCharCode(inputRunes[inputCursor]);
        inputCursor++;
      }
    }

    return result;
  }

  /// Index of the next empty unrevealed hexagon box while answering, or `null`
  /// when not answering or all unrevealed boxes are filled.
  int? get activeCursorIndex {
    if (_phase != GamePhase.answering) return null;
    final available = unrevealedIndices;
    final typedCount = _userInput.runes.length;
    if (typedCount < available.length) {
      return available[typedCount];
    }
    return null;
  }

  /// Full word assembled from locked revealed letters and typed letters in
  /// their exact slot order.
  String get assembledGuess => displayLetters.join();

  int get currentQuestionValue =>
      unrevealedCount * GameConstants.pointsPerLetter;

  /// "Harf Al" is enabled only while reading the question and letters remain.
  bool get canTakeLetter =>
      _phase == GamePhase.reading && unrevealedCount > 0;

  /// "Harf mi almıştık?" is enabled only during the 20s answering window,
  /// while bonus uses and unrevealed letters remain.
  bool get canUseBonusHint =>
      _phase == GamePhase.answering &&
      _bonusHintsRemaining > 0 &&
      unrevealedCount > 0;

  String get bonusHintLabel => _usedBonusHintInCurrentQuestion
      ? GameConstants.repeatedBonusHintLabel
      : GameConstants.defaultBonusHintLabel;

  int get solvedCount => _results.where((r) => r.isCorrect).length;
  int get missedCount => _results.where((r) => !r.isCorrect).length;

  String get formattedMainTime => formatTime(_mainSecondsRemaining);

  static String formatTime(int totalSeconds) {
    final clamped = totalSeconds < 0 ? 0 : totalSeconds;
    final minutes = (clamped ~/ 60).toString().padLeft(2, '0');
    final seconds = (clamped % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  // --- Lifecycle & game flow ---

  Future<void> startNewGame() async {
    _cancelAllTimers();
    _phase = GamePhase.loading;
    _questions = const [];
    _currentIndex = 0;
    _mainSecondsRemaining = GameConstants.mainGameDurationSeconds;
    _answerSecondsRemaining = GameConstants.answerDurationSeconds;
    _score = 0;
    _revealedIndices.clear();
    _userInput = '';
    _hexagonStatus = HexagonStatus.neutral;
    _feedback = null;
    _lastOutcome = null;
    _lastPointsDelta = null;
    _bonusHintsRemaining = GameConstants.maxBonusHintsPerGame;
    _usedBonusHintInCurrentQuestion = false;
    _results.clear();
    _errorMessage = null;
    _safeNotify();

    try {
      final loaded = await _repository.fetchSessionQuestions();
      if (_disposed) return;

      if (loaded.isEmpty) {
        _phase = GamePhase.error;
        _errorMessage = 'Veritabanında uygun soru bulunamadı.';
        _safeNotify();
        return;
      }

      _questions = loaded;
      _phase = GamePhase.reading;
      _startMainTimer();
      _safeNotify();
    } catch (error) {
      if (_disposed) return;
      _phase = GamePhase.error;
      _errorMessage = 'Sorular yüklenirken hata oluştu: $error';
      _safeNotify();
    }
  }

  /// Transitions from question reading mode into the 20-second answering mode,
  /// pausing the 4-minute main timer.
  void enterAnsweringMode() {
    if (_phase != GamePhase.reading || currentQuestion == null) return;

    _mainTimer?.cancel();
    _mainTimer = null;

    _phase = GamePhase.answering;
    _answerSecondsRemaining = GameConstants.answerDurationSeconds;
    _hexagonStatus = HexagonStatus.neutral;
    _feedback = null;
    _startAnswerTimer();
    _safeNotify();
  }

  /// Updates the player's current guess, normalizing Turkish characters and
  /// immediately resetting red error state when editing or deleting.
  /// Input only fills unrevealed hexagon slots; revealed letters stay locked.
  void updateUserInput(String rawValue) {
    if (_phase != GamePhase.answering) return;
    final question = currentQuestion;
    if (question == null) return;

    final maxLength = unrevealedCount;
    var sanitized = sanitizeInput(rawValue);
    final runes = sanitized.runes.toList();
    if (runes.length > maxLength) {
      sanitized = String.fromCharCodes(runes.sublist(0, maxLength));
    }

    if (_hexagonStatus == HexagonStatus.wrong) {
      _hexagonStatus = HexagonStatus.neutral;
    }

    _userInput = sanitized;
    _safeNotify();
  }

  /// Checks the submitted guess against the normalized Turkish answer.
  /// Returns `true` when correct, `false` otherwise.
  bool submitAnswer() {
    if (_phase != GamePhase.answering) return false;
    final question = currentQuestion;
    if (question == null) return false;
    if (_userInput.isEmpty) return false;

    final normalizedGuess = normalizeAnswer(assembledGuess);
    final target = question.normalizedAnswer;

    if (normalizedGuess == target) {
      _handleCorrectAnswer(question);
      return true;
    }

    _hexagonStatus = HexagonStatus.wrong;
    final message = pickWrongAnswerMessage(
      userInput: normalizedGuess,
      correctAnswer: target,
      random: _random,
    );
    _feedback = FeedbackMessage(
      text: message,
      tone: FeedbackTone.error,
    );
    _safeNotify();
    return false;
  }

  /// "Harf Al": reveals one random hidden letter while reading.
  void takeLetter() {
    if (!canTakeLetter) return;
    _revealRandomLetter();
    if (unrevealedCount == 0) {
      _handleAllLettersRevealed();
    } else {
      _safeNotify();
    }
  }

  /// "Harf mi almıştık?": reveals one random hidden letter during answering
  /// mode. Allowed at most 2 times across the entire game.
  void useBonusHint() {
    if (!canUseBonusHint) return;
    _bonusHintsRemaining -= 1;
    _usedBonusHintInCurrentQuestion = true;
    _revealRandomLetter();
    if (unrevealedCount == 0) {
      _handleAllLettersRevealed();
    } else {
      _safeNotify();
    }
  }

  // --- Internal helpers ---

  void _revealRandomLetter() {
    final question = currentQuestion;
    if (question == null) return;

    final available = unrevealedIndices;
    if (available.isEmpty) return;

    final chosenRank = _random.nextInt(available.length);
    final chosenIndex = available[chosenRank];
    _revealedIndices.add(chosenIndex);

    // If revealed mid-typing ("Harf mi almıştık?"), drop only the typed rune
    // sitting at the newly revealed slot so every other typed letter remains
    // in its exact box position.
    if (_phase == GamePhase.answering) {
      final runes = _userInput.runes.toList();
      if (chosenRank < runes.length) {
        runes.removeAt(chosenRank);
        _userInput = String.fromCharCodes(runes);
      }
    }
  }

  void _handleCorrectAnswer(Question question) {
    _cancelAllTimers();

    final earned = unrevealedCount * GameConstants.pointsPerLetter;
    final revealedBeforeFinish = _revealedIndices.length;
    _score += earned;
    _hexagonStatus = HexagonStatus.correct;
    _revealAllIndices(question.letterCount);
    _userInput = question.normalizedAnswer;
    _phase = GamePhase.questionCorrect;
    _lastOutcome = QuestionOutcome.correct;
    _lastPointsDelta = earned;

    _results.add(
      QuestionResult(
        question: question,
        isCorrect: true,
        pointsDelta: earned,
        revealedLetterCount: revealedBeforeFinish,
        outcome: QuestionOutcome.correct,
      ),
    );

    _feedback = FeedbackMessage(
      text: '+$earned Puan! Doğru Cevap!',
      tone: FeedbackTone.success,
    );
    _safeNotify();

    _transitionTimer = Timer(_correctTransitionDuration, _advanceToNextQuestion);
  }

  void _handleAllLettersRevealed() {
    final question = currentQuestion;
    if (question == null) return;
    _cancelAllTimers();

    _phase = GamePhase.questionFailed;
    _hexagonStatus = HexagonStatus.revealed;
    _userInput = question.normalizedAnswer;
    _lastOutcome = QuestionOutcome.allLettersRevealed;
    _lastPointsDelta = 0;

    _results.add(
      QuestionResult(
        question: question,
        isCorrect: false,
        pointsDelta: 0,
        revealedLetterCount: _revealedIndices.length,
        outcome: QuestionOutcome.allLettersRevealed,
      ),
    );

    _feedback = FeedbackMessage(
      text: 'Tüm harfler açıldı! Doğru cevap: ${question.answer}',
      tone: FeedbackTone.warning,
    );
    _safeNotify();

    _transitionTimer = Timer(_failedTransitionDuration, _advanceToNextQuestion);
  }

  void _handleAnswerTimeout() {
    final question = currentQuestion;
    if (question == null) return;
    _cancelAllTimers();

    final penalty = unrevealedCount * GameConstants.pointsPerLetter;
    final revealedBeforeTimeout = _revealedIndices.length;
    _score -= penalty;
    _phase = GamePhase.questionFailed;
    _hexagonStatus = HexagonStatus.revealed;
    _revealAllIndices(question.letterCount);
    _userInput = question.normalizedAnswer;
    _lastOutcome = QuestionOutcome.timeout;
    _lastPointsDelta = -penalty;

    _results.add(
      QuestionResult(
        question: question,
        isCorrect: false,
        pointsDelta: -penalty,
        revealedLetterCount: revealedBeforeTimeout,
        outcome: QuestionOutcome.timeout,
      ),
    );

    _feedback = FeedbackMessage(
      text: 'Süre doldu! -$penalty Puan • Doğru cevap: ${question.answer}',
      tone: FeedbackTone.error,
    );
    _safeNotify();

    _transitionTimer = Timer(_failedTransitionDuration, _advanceToNextQuestion);
  }

  void _handleMainTimeout() {
    _cancelAllTimers();
    _recordRemainingQuestionsAsExpired();
    _phase = GamePhase.gameOver;
    _safeNotify();
  }

  /// Skips the remaining wait time after a correct or failed question reveal.
  void skipTransition() {
    if (_phase != GamePhase.questionFailed &&
        _phase != GamePhase.questionCorrect) {
      return;
    }
    _transitionTimer?.cancel();
    _transitionTimer = null;
    _advanceToNextQuestion();
  }

  void _advanceToNextQuestion() {
    if (_disposed) return;

    if (_currentIndex + 1 >= _questions.length || _mainSecondsRemaining <= 0) {
      if (_currentIndex + 1 < _questions.length && _mainSecondsRemaining <= 0) {
        _currentIndex += 1;
        _recordRemainingQuestionsAsExpired();
      }
      _cancelAllTimers();
      _phase = GamePhase.gameOver;
      _safeNotify();
      return;
    }

    _currentIndex += 1;
    _revealedIndices.clear();
    _userInput = '';
    _hexagonStatus = HexagonStatus.neutral;
    _feedback = null;
    _lastOutcome = null;
    _lastPointsDelta = null;
    _usedBonusHintInCurrentQuestion = false;
    _answerSecondsRemaining = GameConstants.answerDurationSeconds;
    _phase = GamePhase.reading;
    _startMainTimer();
    _safeNotify();
  }

  void _recordRemainingQuestionsAsExpired() {
    for (var i = _currentIndex; i < _questions.length; i++) {
      final q = _questions[i];
      final alreadyRecorded = _results.any((r) => r.question.id == q.id && i == _currentIndex);
      if (alreadyRecorded) continue;
      _results.add(
        QuestionResult(
          question: q,
          isCorrect: false,
          pointsDelta: 0,
          revealedLetterCount: i == _currentIndex ? _revealedIndices.length : 0,
          outcome: QuestionOutcome.mainTimeExpired,
        ),
      );
    }
  }

  void _revealAllIndices(int length) {
    for (var i = 0; i < length; i++) {
      _revealedIndices.add(i);
    }
  }

  void _startMainTimer() {
    _mainTimer?.cancel();
    _mainTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_disposed || _phase != GamePhase.reading) {
        timer.cancel();
        return;
      }
      _mainSecondsRemaining -= 1;
      if (_mainSecondsRemaining <= 0) {
        _mainSecondsRemaining = 0;
        timer.cancel();
        _handleMainTimeout();
        return;
      }
      _safeNotify();
    });
  }

  void _startAnswerTimer() {
    _answerTimer?.cancel();
    _answerTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_disposed || _phase != GamePhase.answering) {
        timer.cancel();
        return;
      }
      _answerSecondsRemaining -= 1;
      if (_answerSecondsRemaining <= 0) {
        _answerSecondsRemaining = 0;
        timer.cancel();
        _handleAnswerTimeout();
        return;
      }
      _safeNotify();
    });
  }

  void _cancelAllTimers() {
    _mainTimer?.cancel();
    _mainTimer = null;
    _answerTimer?.cancel();
    _answerTimer = null;
    _transitionTimer?.cancel();
    _transitionTimer = null;
  }

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _cancelAllTimers();
    super.dispose();
  }
}
