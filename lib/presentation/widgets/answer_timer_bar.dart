import 'package:flutter/material.dart';

import '../../core/constants/game_constants.dart';
import '../../core/theme/app_theme.dart';

/// Countdown progress bar displayed during the 20-second answering mode.
class AnswerTimerBar extends StatelessWidget {
  const AnswerTimerBar({
    super.key,
    required this.secondsRemaining,
    this.compact = false,
  });

  final int secondsRemaining;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final progress =
        (secondsRemaining / GameConstants.answerDurationSeconds).clamp(0.0, 1.0);
    final isUrgent = secondsRemaining <= 5;
    final barColor = isUrgent ? AppColors.wrong : AppColors.gold;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 12 : 14,
        vertical: compact ? 6 : 10,
      ),
      decoration: BoxDecoration(
        color: isUrgent ? AppColors.wrongSoft : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isUrgent ? AppColors.wrong : AppColors.gold.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.hourglass_bottom_rounded,
            size: 18,
            color: barColor,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: compact ? 6 : 8,
                backgroundColor: AppColors.background,
                valueColor: AlwaysStoppedAnimation<Color>(barColor),
              ),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 44,
            child: Text(
              '$secondsRemaining sn',
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: barColor,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
