import 'dart:math';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kelime_oyunu/core/constants/error_messages.dart';
import 'package:kelime_oyunu/core/constants/game_constants.dart';
import 'package:kelime_oyunu/domain/entities/game_state.dart';
import 'package:kelime_oyunu/domain/entities/question.dart';
import 'package:kelime_oyunu/domain/repositories/question_repository.dart';
import 'package:kelime_oyunu/presentation/controllers/game_controller.dart';

class _FakeQuestionRepository implements QuestionRepository {
  _FakeQuestionRepository(this.questions);
  final List<Question> questions;

  @override
  Future<List<Question>> fetchSessionQuestions() async => questions;

  @override
  Future<int> fetchTotalQuestionCount() async => questions.length;
}

String _unrevealedLettersOf(GameController controller) {
  final answerRunes = controller.currentQuestion!.normalizedAnswer.runes.toList();
  return String.fromCharCodes(
    controller.unrevealedIndices.map((i) => answerRunes[i]),
  );
}

List<Question> _build14Questions() {
  final words = <int, List<String>>{
    4: ['Mayo', 'İzmir'.substring(0, 4)], // Use exact lengths below
    5: ['Efekt', 'Bodur'],
    6: ['Merkep', 'Zeytin'],
    7: ['Soğumak', 'Vizesiz'],
    8: ['Girişken', 'Cibinlik'],
    9: ['Olanaksız', 'Eczacılık'],
    10: ['Vukuatlıca', 'Karadeniz'],
  };
  words[4] = ['Mayo', 'İlim'];
  words[10] = ['Cumhuriyet', 'Karadeniz']; // verify 10 chars each
  // Verify exact lengths:
  // 'Cumhuriyet' = 10, 'Kardelenim' = 10
  words[10] = ['Cumhuriyet', 'Kardelenim'];

  final list = <Question>[];
  var id = 1;
  for (var len = 4; len <= 10; len++) {
    for (final w in words[len]!) {
      list.add(
        Question(
          id: id++,
          letterCount: len,
          wordCount: 1,
          question: '$len harfli soru #$id',
          answer: w,
          origin: 'Türkçe',
        ),
      );
    }
  }
  return list;
}

void main() {
  group('GameController timers and scoring', () {
    test('main timer ticks in reading mode and pauses in answering mode', () {
      fakeAsync((async) {
        final controller = GameController(
          repository: _FakeQuestionRepository(_build14Questions()),
          random: Random(1),
        );
        addTearDown(controller.dispose);

        controller.startNewGame();
        async.flushMicrotasks();

        expect(controller.phase, GamePhase.reading);
        expect(controller.mainSecondsRemaining, 240);

        async.elapse(const Duration(seconds: 5));
        expect(controller.mainSecondsRemaining, 235);

        controller.enterAnsweringMode();
        expect(controller.phase, GamePhase.answering);
        expect(controller.answerSecondsRemaining, 20);

        async.elapse(const Duration(seconds: 7));
        expect(controller.mainSecondsRemaining, 235); // paused!
        expect(controller.answerSecondsRemaining, 13);
      });
    });

    test('20s answer timeout deducts unrevealed * 100 (allows negative score) and advances', () {
      fakeAsync((async) {
        final controller = GameController(
          repository: _FakeQuestionRepository(_build14Questions()),
          random: Random(2),
        );
        addTearDown(controller.dispose);

        controller.startNewGame();
        async.flushMicrotasks();

        // Take 1 letter on a 4-letter word -> 3 unrevealed (300 value)
        controller.takeLetter();
        expect(controller.currentQuestionValue, 300);

        controller.enterAnsweringMode();
        async.elapse(const Duration(seconds: 20));

        expect(controller.phase, GamePhase.questionFailed);
        expect(controller.score, -300);
        expect(controller.hexagonStatus, HexagonStatus.revealed);
        expect(controller.missedCount, 1);

        // Still showing correct answer after 4 seconds
        async.elapse(const Duration(seconds: 4));
        expect(controller.currentIndex, 0);
        expect(controller.phase, GamePhase.questionFailed);

        // Advances after full 5 seconds
        async.elapse(const Duration(seconds: 1));
        expect(controller.currentIndex, 1);
        expect(controller.phase, GamePhase.reading);
        expect(controller.hexagonStatus, HexagonStatus.neutral);
      });
    });

    test('skipTransition immediately advances from failed reveal and resumes main timer', () {
      fakeAsync((async) {
        final controller = GameController(
          repository: _FakeQuestionRepository(_build14Questions()),
          random: Random(9),
        );
        addTearDown(controller.dispose);

        controller.startNewGame();
        async.flushMicrotasks();

        controller.enterAnsweringMode();
        async.elapse(const Duration(seconds: 20));
        expect(controller.phase, GamePhase.questionFailed);
        expect(controller.currentIndex, 0);

        controller.skipTransition();
        expect(controller.currentIndex, 1);
        expect(controller.phase, GamePhase.reading);

        async.elapse(const Duration(seconds: 2));
        expect(controller.mainSecondsRemaining, 238);
      });
    });

    test('correct answer turns green, adds score, waits 2s, and advances', () {
      fakeAsync((async) {
        final controller = GameController(
          repository: _FakeQuestionRepository(_build14Questions()),
          random: Random(3),
        );
        addTearDown(controller.dispose);

        controller.startNewGame();
        async.flushMicrotasks();

        controller.takeLetter(); // 400 -> 300
        controller.enterAnsweringMode();
        controller.updateUserInput(_unrevealedLettersOf(controller).toLowerCase()); // lowercase Turkish normalization

        final ok = controller.submitAnswer();
        expect(ok, isTrue);
        expect(controller.phase, GamePhase.questionCorrect);
        expect(controller.hexagonStatus, HexagonStatus.correct);
        expect(controller.score, 300);
        expect(controller.solvedCount, 1);

        async.elapse(const Duration(seconds: 1));
        expect(controller.currentIndex, 0);

        async.elapse(const Duration(seconds: 1));
        expect(controller.currentIndex, 1);
        expect(controller.phase, GamePhase.reading);
      });
    });

    test('wrong answer turns red, shows witty message for 1-off, resets on edit', () {
      fakeAsync((async) {
        final controller = GameController(
          repository: _FakeQuestionRepository(_build14Questions()),
          random: Random(4),
        );
        addTearDown(controller.dispose);

        controller.startNewGame();
        async.flushMicrotasks();

        controller.enterAnsweringMode();
        controller.updateUserInput('mayi'); // 1 letter off from MAYO
        final ok = controller.submitAnswer();

        expect(ok, isFalse);
        expect(controller.hexagonStatus, HexagonStatus.wrong);
        expect(oneLetterOffMessages, contains(controller.feedback?.text));

        // Editing immediately clears red status
        controller.updateUserInput('may');
        expect(controller.hexagonStatus, HexagonStatus.neutral);
      });
    });

    test('Harf Al disabled in answering mode and auto-advances when all letters revealed', () {
      fakeAsync((async) {
        final controller = GameController(
          repository: _FakeQuestionRepository(_build14Questions()),
          random: Random(5),
        );
        addTearDown(controller.dispose);

        controller.startNewGame();
        async.flushMicrotasks();

        expect(controller.canTakeLetter, isTrue);
        controller.takeLetter();
        controller.takeLetter();
        controller.takeLetter();
        expect(controller.unrevealedCount, 1);
        expect(controller.currentQuestionValue, 100);

        // Disabled during answering mode
        controller.enterAnsweringMode();
        expect(controller.canTakeLetter, isFalse);
        controller.takeLetter();
        expect(controller.unrevealedCount, 1);

        // Test all-letters-revealed on question 2 (4 letters)
        controller.updateUserInput(_unrevealedLettersOf(controller));
        controller.submitAnswer();
        async.elapse(const Duration(seconds: 4));

        expect(controller.currentIndex, 1);
        controller.takeLetter();
        controller.takeLetter();
        controller.takeLetter();
        controller.takeLetter();

        expect(controller.phase, GamePhase.questionFailed);
        expect(controller.score, 100); // 0 penalty for all letters revealed
        async.elapse(GameConstants.failedTransitionDuration);
        expect(controller.currentIndex, 2);
      });
    });

    test('Harf mi almıştık? respects answering-only, dynamic label, reset, and 2-use limit', () {
      fakeAsync((async) {
        final controller = GameController(
          repository: _FakeQuestionRepository(_build14Questions()),
          random: Random(6),
        );
        addTearDown(controller.dispose);

        controller.startNewGame();
        async.flushMicrotasks();

        // Disabled in reading mode
        expect(controller.canUseBonusHint, isFalse);
        expect(controller.bonusHintLabel, 'Harf mi almıştık?');

        controller.enterAnsweringMode();
        expect(controller.canUseBonusHint, isTrue);

        // First use in question 1
        controller.useBonusHint();
        expect(controller.bonusHintsRemaining, 1);
        expect(controller.bonusHintLabel, 'Bir harf daha mı almıştık?');
        expect(controller.currentQuestionValue, 300);

        // Finish question 1 -> label resets on question 2
        controller.updateUserInput(_unrevealedLettersOf(controller));
        controller.submitAnswer();
        async.elapse(const Duration(seconds: 4));

        expect(controller.currentIndex, 1);
        expect(controller.bonusHintLabel, 'Harf mi almıştık?');
        expect(controller.bonusHintsRemaining, 1);

        // Second use across entire game
        controller.enterAnsweringMode();
        expect(controller.canUseBonusHint, isTrue);
        controller.useBonusHint();
        expect(controller.bonusHintsRemaining, 0);
        expect(controller.canUseBonusHint, isFalse);
        expect(controller.bonusHintLabel, 'Bir harf daha mı almıştık?');

        // Advance to question 3 -> permanently disabled
        controller.updateUserInput(_unrevealedLettersOf(controller));
        controller.submitAnswer();
        async.elapse(const Duration(seconds: 4));
        controller.enterAnsweringMode();
        expect(controller.canUseBonusHint, isFalse);
      });
    });

    test('main timer hitting zero ends game immediately', () {
      fakeAsync((async) {
        final controller = GameController(
          repository: _FakeQuestionRepository(_build14Questions()),
          random: Random(7),
        );
        addTearDown(controller.dispose);

        controller.startNewGame();
        async.flushMicrotasks();

        async.elapse(const Duration(seconds: 240));
        expect(controller.phase, GamePhase.gameOver);
        expect(controller.mainSecondsRemaining, 0);
        expect(controller.missedCount, 14);
      });
    });

    test('completing all 14 questions ends game', () {
      fakeAsync((async) {
        final questions = _build14Questions();
        final controller = GameController(
          repository: _FakeQuestionRepository(questions),
          random: Random(8),
        );
        addTearDown(controller.dispose);

        controller.startNewGame();
        async.flushMicrotasks();

        for (final q in questions) {
          controller.enterAnsweringMode();
          controller.updateUserInput(q.answer);
          expect(controller.submitAnswer(), isTrue);
          async.elapse(const Duration(seconds: 4));
        }

        expect(controller.phase, GamePhase.gameOver);
        expect(controller.solvedCount, 14);
        expect(controller.missedCount, 0);
        // 2 * (4+5+6+7+8+9+10) * 100 = 2 * 49 * 100 = 9800
        expect(controller.score, 9800);
      });
    });

    test('typing skips revealed letters, clamps to unrevealed count, and never overwrites hints', () {
      fakeAsync((async) {
        final controller = GameController(
          repository: _FakeQuestionRepository(_build14Questions()),
          random: Random(42),
        );
        addTearDown(controller.dispose);

        controller.startNewGame();
        async.flushMicrotasks();

        // Answer is MAYO (4 letters)
        controller.takeLetter();
        expect(controller.revealedIndices.length, 1);
        final revealedIdx = controller.revealedIndices.first;
        final revealedChar =
            controller.currentQuestion!.normalizedAnswer[revealedIdx];

        controller.enterAnsweringMode();

        // Typing more than unrevealedCount (3) clamps to 3 chars
        controller.updateUserInput('ZZZZZ');
        expect(controller.userInput, 'ZZZ');
        expect(controller.displayLetters[revealedIdx], revealedChar);
        expect(controller.activeCursorIndex, isNull);

        // Backspace removes only typed chars; revealed box stays locked
        controller.updateUserInput('Z');
        expect(controller.displayLetters[revealedIdx], revealedChar);
        expect(controller.userInput, 'Z');

        // Cursor points to the 2nd unrevealed box (skipping revealedIdx)
        expect(controller.activeCursorIndex, controller.unrevealedIndices[1]);

        // Submitting only the unrevealed letters assembles full word MAYO
        controller.updateUserInput(_unrevealedLettersOf(controller));
        expect(controller.assembledGuess, 'MAYO');
        expect(controller.submitAnswer(), isTrue);
        expect(controller.score, 300);
      });
    });

    test('mid-typing bonus hint locks revealed slot without shifting other typed letters', () {
      fakeAsync((async) {
        final controller = GameController(
          repository: _FakeQuestionRepository(_build14Questions()),
          random: Random(1),
        );
        addTearDown(controller.dispose);

        controller.startNewGame();
        async.flushMicrotasks();

        controller.enterAnsweringMode();
        // Type all 4 letters (e.g. X1 X2 X3 X4) for MAYO
        controller.updateUserInput('BCDE');
        expect(controller.displayLetters, ['B', 'C', 'D', 'E']);

        controller.useBonusHint();
        final revealedIdx = controller.revealedIndices.first;
        final revealedChar =
            controller.currentQuestion!.normalizedAnswer[revealedIdx];

        final expected = ['B', 'C', 'D', 'E'];
        expected[revealedIdx] = revealedChar;

        expect(controller.displayLetters, expected);
        expect(controller.userInput.length, 3);
      });
    });
  });
}
