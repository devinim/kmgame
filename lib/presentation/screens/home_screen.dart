import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/game_state.dart';
import '../controllers/game_controller.dart';
import '../widgets/hexagon_tile.dart';
import 'game_screen.dart';

/// Landing screen introducing the game rules, total available question count,
/// and launching a new session.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<GameController>().loadTotalQuestionCount();
    });
  }

  @override
  Widget build(BuildContext context) {
    const sampleLetters = ['K', 'E', 'L', 'İ', 'M', 'E'];
    final totalQuestionCount =
        context.select<GameController, int?>((c) => c.totalQuestionCount);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(sampleLetters.length, (i) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: HexagonTile(
                          width: 42,
                          height: 48,
                          letter: sampleLetters[i],
                          status: i.isEven
                              ? HexagonStatus.neutral
                              : HexagonStatus.correct,
                          isRevealed: i.isEven,
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'KELİME OYUNU',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: AppColors.gold,
                      letterSpacing: 2.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '4 harfliden 10 harfliye 14 soru, 4 dakika süre!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (totalQuestionCount != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.goldSoft,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: AppColors.gold.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Text(
                        'Bu versiyonda toplam $totalQuestionCount soru var',
                        key: const Key('total_question_count_text'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.gold,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 28),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Column(
                      children: [
                        _RuleRow(
                          icon: Icons.timer_outlined,
                          text: '4 dakika ana süre, cevaplarken 20 saniye ek süre.',
                        ),
                        SizedBox(height: 12),
                        _RuleRow(
                          icon: Icons.lightbulb_outline_rounded,
                          text:
                              'Her açılmamış harf 100 puan değerindedir. Süre biterse o kadar puan düşülür.',
                        ),
                        SizedBox(height: 12),
                        _RuleRow(
                          icon: Icons.psychology_alt_outlined,
                          text:
                              'Cevaplama modunda tüm oyun boyunca 2 kez "Harf mi almıştık?" hakkı!',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton.icon(
                      key: const Key('start_game_button'),
                      onPressed: () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute<void>(
                            builder: (_) => const GameScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.play_arrow_rounded, size: 26),
                      label: const Text(
                        'OYUNA BAŞLA',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RuleRow extends StatelessWidget {
  const _RuleRow({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.gold, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textPrimary,
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}
