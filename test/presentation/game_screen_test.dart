import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kelime_oyunu/core/theme/app_theme.dart';
import 'package:kelime_oyunu/domain/entities/question.dart';
import 'package:kelime_oyunu/domain/repositories/question_repository.dart';
import 'package:kelime_oyunu/presentation/controllers/game_controller.dart';
import 'package:kelime_oyunu/presentation/screens/game_screen.dart';
import 'package:provider/provider.dart';

class _SingleQuestionRepo implements QuestionRepository {
  @override
  Future<List<Question>> fetchSessionQuestions() async => const [
        Question(
          id: 1,
          letterCount: 10,
          wordCount: 1,
          question: 'Türkiye Cumhuriyeti kavramını ifade eden on harfli kelime.',
          answer: 'Cumhuriyet',
          origin: 'Arapça',
          extraHint: 'isim',
        ),
      ];

  @override
  Future<int> fetchTotalQuestionCount() async => 1;
}

void main() {
  testWidgets('GameScreen renders 10-letter hexagon grid with no overflow on 360x640 and toggles buttons on tap', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final controller = GameController(
      repository: _SingleQuestionRepo(),
      random: Random(10),
    );

    await controller.startNewGame();

    await tester.pumpWidget(
      ChangeNotifierProvider<GameController>.value(
        value: controller,
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: const GameScreen(autoStart: false),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Köken: Arapça'), findsOneWidget);
    expect(find.text('İsim'), findsOneWidget);

    // Reading mode button states
    final takeLetterBefore = tester.widget<OutlinedButton>(
      find.byKey(const Key('take_letter_button')),
    );
    final bonusHintBefore = tester.widget<OutlinedButton>(
      find.byKey(const Key('bonus_hint_button')),
    );
    expect(takeLetterBefore.onPressed, isNotNull);
    expect(bonusHintBefore.onPressed, isNull);

    // Tap hexagon grid -> answering mode
    await tester.tap(find.byKey(const Key('hexagon_grid_tap_area')));
    await tester.pump();

    final takeLetterAfter = tester.widget<OutlinedButton>(
      find.byKey(const Key('take_letter_button')),
    );
    final bonusHintAfter = tester.widget<OutlinedButton>(
      find.byKey(const Key('bonus_hint_button')),
    );
    expect(takeLetterAfter.onPressed, isNull);
    expect(bonusHintAfter.onPressed, isNotNull);
    expect(find.text('Harf mi almıştık?'), findsOneWidget);

    // Press bonus hint -> label changes
    final bonusHintFinder = find.byKey(const Key('bonus_hint_button'));
    await tester.ensureVisible(bonusHintFinder);
    await tester.pumpAndSettle();
    await tester.tap(bonusHintFinder);
    await tester.pump();
    expect(find.text('Bir harf daha mı almıştık?'), findsOneWidget);

    // Typing into hidden TextField must not overwrite the revealed letter
    final revealedIdx = controller.revealedIndices.first;
    final revealedChar =
        controller.currentQuestion!.normalizedAnswer[revealedIdx];
    await tester.enterText(
      find.byKey(const Key('hidden_answer_textfield')),
      'ZZZZZZZZZZ',
    );
    await tester.pump();
    expect(controller.displayLetters[revealedIdx], revealedChar);
    expect(controller.userInput.length, controller.unrevealedCount);
    expect(tester.takeException(), isNull);

    // Dispose widget tree and controller timers before invariant check.
    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
  });

  testWidgets('interactive controls stay strictly above soft keyboard on 360x640 with 260px inset', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final controller = GameController(
      repository: _SingleQuestionRepo(),
      random: Random(11),
    );
    await controller.startNewGame();

    const keyboardHeight = 260.0;
    const keyboardTopY = 640.0 - keyboardHeight;

    await tester.pumpWidget(
      ChangeNotifierProvider<GameController>.value(
        value: controller,
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: const MediaQuery(
            data: MediaQueryData(
              size: Size(360, 640),
              viewInsets: EdgeInsets.only(bottom: keyboardHeight),
            ),
            child: GameScreen(autoStart: false),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Tap hexagons to enter answering mode (scroll into view first if needed).
    final hexFinder = find.byKey(const Key('hexagon_grid_tap_area'));
    await tester.ensureVisible(hexFinder);
    await tester.pumpAndSettle();
    await tester.tap(hexFinder);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Ensure bottom action row auto-scrolls into view above the keyboard.
    await tester.ensureVisible(find.byKey(const Key('bonus_hint_button')));
    await tester.pumpAndSettle();

    for (final key in const [
      Key('hexagon_grid_tap_area'),
      Key('submit_answer_button'),
      Key('take_letter_button'),
      Key('bonus_hint_button'),
    ]) {
      final rect = tester.getRect(find.byKey(key));
      expect(
        rect.bottom,
        lessThanOrEqualTo(keyboardTopY),
        reason: '$key should stay above the keyboard ($keyboardTopY), got ${rect.bottom}',
      );
    }

    // Bonus hint button should be directly tappable without scrolling.
    await tester.tap(find.byKey(const Key('bonus_hint_button')));
    await tester.pump();
    expect(find.text('Bir harf daha mı almıştık?'), findsOneWidget);

    // Submitting a wrong answer displays FeedbackBanner while keeping everything above keyboard.
    await tester.enterText(
      find.byKey(const Key('hidden_answer_textfield')),
      'YANLIS',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('submit_answer_button')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    for (final key in const [
      Key('hexagon_grid_tap_area'),
      Key('submit_answer_button'),
      Key('take_letter_button'),
      Key('bonus_hint_button'),
    ]) {
      final rect = tester.getRect(find.byKey(key));
      expect(
        rect.bottom,
        lessThanOrEqualTo(keyboardTopY),
        reason: '$key should stay above the keyboard even with feedback banner, got ${rect.bottom}',
      );
    }

    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
  });

  testWidgets('falls back to full-page scrolling cleanly on ultra-short landscape viewport', (tester) async {
    await tester.binding.setSurfaceSize(const Size(640, 220));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final controller = GameController(
      repository: _SingleQuestionRepo(),
      random: Random(12),
    );
    await controller.startNewGame();

    await tester.pumpWidget(
      ChangeNotifierProvider<GameController>.value(
        value: controller,
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: const GameScreen(autoStart: false),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);

    controller.enterAnsweringMode();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
  });

  testWidgets('tapping hexagon grid reopens keyboard after Android dismisses it while focused', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final controller = GameController(
      repository: _SingleQuestionRepo(),
      random: Random(13),
    );
    await controller.startNewGame();

    await tester.pumpWidget(
      ChangeNotifierProvider<GameController>.value(
        value: controller,
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: const GameScreen(autoStart: false),
        ),
      ),
    );
    await tester.pump();

    // First tap enters answering mode and opens the soft keyboard.
    await tester.tap(find.byKey(const Key('hexagon_grid_tap_area')));
    await tester.pump();
    expect(tester.testTextInput.isVisible, isTrue);

    // Simulate Android Back/dismiss hiding IME while FocusNode stays focused.
    tester.testTextInput.hide();
    await tester.pump();
    expect(tester.testTextInput.isVisible, isFalse);

    // Tapping the hexagon boxes again must invoke TextInput.show.
    await tester.tap(find.byKey(const Key('hexagon_grid_tap_area')));
    await tester.pump();
    expect(tester.testTextInput.isVisible, isTrue);

    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
  });

  testWidgets('places hexagon grid right below question card on tall mobile screen', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final controller = GameController(
      repository: _SingleQuestionRepo(),
      random: Random(14),
    );
    await controller.startNewGame();

    await tester.pumpWidget(
      ChangeNotifierProvider<GameController>.value(
        value: controller,
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: const GameScreen(autoStart: false),
        ),
      ),
    );
    await tester.pump();

    final questionRect = tester.getRect(
      find.text('Türkiye Cumhuriyeti kavramını ifade eden on harfli kelime.'),
    );
    final hexRect = tester.getRect(find.byKey(const Key('hexagon_grid_tap_area')));
    expect(hexRect.top - questionRect.bottom, lessThan(120));
    expect(hexRect.bottom, lessThan(600));

    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
  });

  testWidgets('shows prominent AnswerRevealCard on timeout and allows skipping to next question', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final controller = GameController(
      repository: _TwoQuestionRepo(),
      random: Random(15),
    );
    await controller.startNewGame();

    await tester.pumpWidget(
      ChangeNotifierProvider<GameController>.value(
        value: controller,
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: const GameScreen(autoStart: false),
        ),
      ),
    );
    await tester.pump();

    controller.enterAnsweringMode();
    // Advance 20s to trigger timeout and reveal card
    await tester.pump(const Duration(seconds: 20));
    await tester.pump();

    expect(find.byKey(const Key('answer_reveal_card')), findsOneWidget);
    expect(find.text('DOĞRU CEVAP'), findsOneWidget);
    expect(find.text('Cumhuriyet'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('skip_reveal_button')));
    await tester.tap(find.byKey(const Key('skip_reveal_button')));
    await tester.pump();

    expect(controller.currentIndex, 1);
    expect(find.byKey(const Key('answer_reveal_card')), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
  });
}

class _TwoQuestionRepo implements QuestionRepository {
  @override
  Future<List<Question>> fetchSessionQuestions() async => const [
        Question(
          id: 1,
          letterCount: 10,
          wordCount: 1,
          question: 'Türkiye Cumhuriyeti kavramını ifade eden on harfli kelime.',
          answer: 'Cumhuriyet',
          origin: 'Arapça',
          extraHint: 'isim',
        ),
        Question(
          id: 2,
          letterCount: 4,
          wordCount: 1,
          question: 'Deniz ya da havuza girerken giyilen tek parçalı kıyafet.',
          answer: 'Mayo',
        ),
      ];

  @override
  Future<int> fetchTotalQuestionCount() async => 2;
}
