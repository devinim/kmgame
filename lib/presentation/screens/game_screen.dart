import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/turkish_text.dart';
import '../../domain/entities/game_state.dart';
import '../controllers/game_controller.dart';
import '../widgets/answer_reveal_card.dart';
import '../widgets/answer_timer_bar.dart';
import '../widgets/feedback_banner.dart';
import '../widgets/game_header.dart';
import '../widgets/helper_buttons.dart';
import '../widgets/hexagon_grid.dart';
import '../widgets/question_card.dart';
import 'game_over_screen.dart';
import 'home_screen.dart';

/// Main active gameplay screen managing the hidden keyboard input and
/// reactive game UI.
class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    this.autoStart = true,
  });

  /// Allows tests to inject a pre-populated [GameController] without calling
  /// [GameController.startNewGame] automatically.
  final bool autoStart;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  int _lastSyncedQuestionIndex = -1;
  GamePhase? _lastSyncedPhase;
  double _lastBottomInset = 0;
  String? _lastFeedbackText;
  bool _navigatedToGameOver = false;
  late GameController _controller;

  @override
  void initState() {
    super.initState();
    _controller = context.read<GameController>();
    _controller.addListener(_onControllerChanged);

    if (widget.autoStart) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _controller.startNewGame();
      });
    } else {
      _lastSyncedQuestionIndex = _controller.currentIndex;
      _lastSyncedPhase = _controller.phase;
    }
  }

  void _onControllerChanged() {
    if (!mounted) return;

    final currentPhase = _controller.phase;
    final currentIdx = _controller.currentIndex;

    if (currentIdx != _lastSyncedQuestionIndex ||
        (currentPhase != GamePhase.answering &&
            _lastSyncedPhase == GamePhase.answering)) {
      _textController.clear();
      if (currentPhase != GamePhase.answering && _focusNode.hasFocus) {
        _focusNode.unfocus();
      }
    } else if (currentPhase == GamePhase.answering &&
        _textController.text != _controller.userInput) {
      final synced = _controller.userInput;
      _textController.value = TextEditingValue(
        text: synced,
        selection: TextSelection.collapsed(offset: synced.length),
      );
    }

    _lastSyncedQuestionIndex = currentIdx;
    _lastSyncedPhase = currentPhase;

    if (currentPhase == GamePhase.gameOver && !_navigatedToGameOver) {
      _navigatedToGameOver = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => const GameOverScreen(),
          ),
        );
      });
    }
  }

  void _showKeyboard() {
    final editableState =
        _focusNode.context?.findAncestorStateOfType<EditableTextState>();
    if (_focusNode.hasFocus) {
      if (editableState != null) {
        editableState.requestKeyboard();
      } else {
        SystemChannels.textInput.invokeMethod<void>('TextInput.show');
      }
    } else {
      _focusNode.requestFocus();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _controller.phase != GamePhase.answering) return;
        final state =
            _focusNode.context?.findAncestorStateOfType<EditableTextState>();
        if (state != null) {
          state.requestKeyboard();
        } else {
          SystemChannels.textInput.invokeMethod<void>('TextInput.show');
        }
      });
    }
  }

  void _handleHexagonTap() {
    if (_controller.phase == GamePhase.reading) {
      _controller.enterAnsweringMode();
    }
    if (_controller.phase == GamePhase.answering) {
      _showKeyboard();
    }
  }

  void _handleTextChanged(String rawValue) {
    final question = _controller.currentQuestion;
    if (question == null) return;

    final maxLength = _controller.unrevealedCount;
    var sanitized = sanitizeInput(rawValue);
    final runes = sanitized.runes.toList();
    if (runes.length > maxLength) {
      sanitized = String.fromCharCodes(runes.sublist(0, maxLength));
    }

    if (sanitized != rawValue) {
      _textController.value = TextEditingValue(
        text: sanitized,
        selection: TextSelection.collapsed(offset: sanitized.length),
      );
    }

    _controller.updateUserInput(sanitized);
  }

  void _handleBonusHintPressed() {
    _controller.useBonusHint();
    if (_controller.phase == GamePhase.answering) {
      _showKeyboard();
    }
  }

  void _handleSubmit() {
    final isCorrect = _controller.submitAnswer();
    if (!isCorrect && _controller.phase == GamePhase.answering) {
      // Keep the keyboard open so the player can backspace and retry rapidly.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _controller.phase == GamePhase.answering) {
          _showKeyboard();
        }
      });
    }
  }

  Future<void> _confirmExit() async {
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Oyundan Çık'),
        content: const Text('Mevcut oyun ilerlemesi kaybolacak. Emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'Çık',
              style: TextStyle(color: AppColors.wrong),
            ),
          ),
        ],
      ),
    );

    if (shouldExit == true && mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const HomeScreen()),
      );
    }
  }

  void _scrollToOffset(double Function(ScrollPosition position) targetBuilder) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      final position = _scrollController.position;
      final target = targetBuilder(position).clamp(0.0, position.maxScrollExtent);
      _scrollController.animateTo(
        target,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
      );
    });
  }

  void _scrollToBottom() => _scrollToOffset((p) => p.maxScrollExtent);

  void _scrollToTop() => _scrollToOffset((_) => 0);

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    _textController.dispose();
    _focusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GameController>(
      builder: (context, controller, _) {
        if (controller.phase == GamePhase.loading) {
          return const Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: AppColors.gold),
                  SizedBox(height: 16),
                  Text(
                    'Sorular hazırlanıyor...',
                    style: TextStyle(
                      fontSize: 16,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        if (controller.phase == GamePhase.error) {
          return Scaffold(
            body: SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        size: 52,
                        color: AppColors.wrong,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        controller.errorMessage ?? 'Bir hata oluştu.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 15,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: controller.startNewGame,
                        child: const Text('Tekrar Dene'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        final question = controller.currentQuestion;
        if (question == null) {
          return const Scaffold(body: SizedBox.shrink());
        }

        final isAnswering = controller.phase == GamePhase.answering;
        final isFailed = controller.phase == GamePhase.questionFailed;
        final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
        final isKeyboardOpen = bottomInset > 0;
        final feedbackText = controller.feedback?.text;

        if (bottomInset > _lastBottomInset) {
          _scrollToBottom();
        } else if (bottomInset == 0 && _lastBottomInset > 0) {
          _scrollToTop();
        } else if (isKeyboardOpen &&
            isAnswering &&
            feedbackText != _lastFeedbackText) {
          _scrollToBottom();
        }
        _lastBottomInset = bottomInset;
        _lastFeedbackText = feedbackText;

        Widget buildHiddenTextField() => SizedBox(
              width: 1,
              height: 1,
              child: Opacity(
                opacity: 0,
                child: TextField(
                  key: const Key('hidden_answer_textfield'),
                  controller: _textController,
                  focusNode: _focusNode,
                  autofocus: false,
                  autocorrect: false,
                  enableSuggestions: false,
                  enableInteractiveSelection: false,
                  keyboardType: TextInputType.text,
                  textCapitalization: TextCapitalization.characters,
                  textInputAction: TextInputAction.done,
                  onChanged: _handleTextChanged,
                  onSubmitted: (_) => _handleSubmit(),
                ),
              ),
            );

        return Scaffold(
          resizeToAvoidBottomInset: true,
          appBar: AppBar(
            toolbarHeight: isKeyboardOpen ? 44 : kToolbarHeight,
            leading: IconButton(
              icon: const Icon(Icons.close_rounded),
              tooltip: 'Ana Sayfa',
              onPressed: _confirmExit,
            ),
            title: const Text(
              'KELİME OYUNU',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.5,
                color: AppColors.gold,
              ),
            ),
          ),
          body: SafeArea(
            bottom: !isKeyboardOpen,
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: EdgeInsets.fromLTRB(
                16,
                4,
                16,
                isKeyboardOpen ? 8 : 20,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 580),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      buildHiddenTextField(),
                      GameHeader(
                        questionNumber: controller.currentIndex + 1,
                        totalQuestions: controller.totalQuestions,
                        mainSecondsRemaining: controller.mainSecondsRemaining,
                        isMainTimerPaused: controller.isMainTimerPaused,
                        score: controller.score,
                        questionValue: controller.currentQuestionValue,
                        compact: isKeyboardOpen,
                      ),
                      SizedBox(height: isKeyboardOpen ? 8 : 14),
                      if (isAnswering) ...[
                        AnswerTimerBar(
                          secondsRemaining: controller.answerSecondsRemaining,
                          compact: isKeyboardOpen,
                        ),
                        SizedBox(height: isKeyboardOpen ? 8 : 12),
                      ],
                      QuestionCard(
                        question: question,
                        compact: isKeyboardOpen,
                      ),
                      SizedBox(height: isKeyboardOpen ? 10 : 16),
                      HexagonGrid(
                        letterCount: question.letterCount,
                        displayLetters: controller.displayLetters,
                        revealedIndices: controller.revealedIndices,
                        activeCursorIndex: controller.activeCursorIndex,
                        status: controller.hexagonStatus,
                        onTap: _handleHexagonTap,
                      ),
                      if (isFailed) ...[
                        const SizedBox(height: 12),
                        AnswerRevealCard(
                          answer: question.answer,
                          outcome: controller.lastOutcome,
                          pointsDelta: controller.lastPointsDelta ?? 0,
                          onNext: controller.skipTransition,
                        ),
                      ] else if (controller.feedback != null) ...[
                        SizedBox(height: isKeyboardOpen ? 4 : 8),
                        FeedbackBanner(
                          message: controller.feedback,
                          compact: isKeyboardOpen,
                        ),
                      ],
                      if (controller.phase == GamePhase.reading) ...[
                        SizedBox(height: isKeyboardOpen ? 4 : 6),
                        const Text(
                          'Cevaplamak için harf kutularına dokunun',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textMuted,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ] else if (isAnswering) ...[
                        SizedBox(height: isKeyboardOpen ? 6 : 10),
                        SizedBox(
                          height: isKeyboardOpen ? 40 : 46,
                          child: ElevatedButton.icon(
                            key: const Key('submit_answer_button'),
                            onPressed: controller.userInput.isEmpty
                                ? null
                                : _handleSubmit,
                            icon: const Icon(Icons.check_rounded, size: 20),
                            label: const Text('Cevabı Onayla'),
                          ),
                        ),
                      ],
                      SizedBox(height: isKeyboardOpen ? 8 : 14),
                      HelperButtons(
                        canTakeLetter: controller.canTakeLetter,
                        onTakeLetter: controller.takeLetter,
                        canUseBonusHint: controller.canUseBonusHint,
                        bonusHintLabel: controller.bonusHintLabel,
                        bonusHintsRemaining: controller.bonusHintsRemaining,
                        onUseBonusHint: _handleBonusHintPressed,
                        compact: isKeyboardOpen,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
