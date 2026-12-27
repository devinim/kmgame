import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../controllers/game_controller.dart';

/// Top status bar showing question number, main countdown timer, score,
/// and current question potential value.
class GameHeader extends StatelessWidget {
  const GameHeader({
    super.key,
    required this.questionNumber,
    required this.totalQuestions,
    required this.mainSecondsRemaining,
    required this.isMainTimerPaused,
    required this.score,
    required this.questionValue,
    this.compact = false,
  });

  final int questionNumber;
  final int totalQuestions;
  final int mainSecondsRemaining;
  final bool isMainTimerPaused;
  final int score;
  final int questionValue;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final isLowTime = mainSecondsRemaining <= 30;
    final timerColor = isMainTimerPaused
        ? AppColors.textSecondary
        : (isLowTime ? AppColors.wrong : AppColors.textPrimary);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: _StatusChip(
                icon: Icons.help_outline_rounded,
                label: '$questionNumber / $totalQuestions',
                color: AppColors.textPrimary,
                compact: compact,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 10 : 12,
                vertical: compact ? 5 : 7,
              ),
              decoration: BoxDecoration(
                color: isMainTimerPaused
                    ? AppColors.surface
                    : (isLowTime ? AppColors.wrongSoft : AppColors.surfaceElevated),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isMainTimerPaused
                      ? AppColors.border
                      : (isLowTime ? AppColors.wrong : AppColors.gold.withValues(alpha: 0.45)),
                  width: 1.4,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isMainTimerPaused
                        ? Icons.pause_circle_outline_rounded
                        : Icons.timer_outlined,
                    size: compact ? 15 : 17,
                    color: timerColor,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    GameController.formatTime(mainSecondsRemaining),
                    style: TextStyle(
                      fontSize: compact ? 15 : 17,
                      fontWeight: FontWeight.w800,
                      color: timerColor,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: _StatusChip(
                icon: Icons.stars_rounded,
                label: '$score',
                color: score < 0 ? AppColors.wrong : AppColors.gold,
                compact: compact,
              ),
            ),
          ],
        ),
        SizedBox(height: compact ? 6 : 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 10 : 12,
                vertical: compact ? 2 : 4,
              ),
              decoration: BoxDecoration(
                color: AppColors.goldSoft,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: AppColors.gold.withValues(alpha: 0.35)),
              ),
              child: Text(
                'Soru Değeri: $questionValue Puan',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.gold,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.icon,
    required this.label,
    required this.color,
    this.compact = false,
  });

  final IconData icon;
  final String label;
  final Color color;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: compact ? 5 : 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: color,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
