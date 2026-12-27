import 'package:flutter/material.dart';

import '../../core/constants/game_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/question_result.dart';

/// Prominent high-contrast reveal card shown when the player misses a question
/// (timeout or all letters revealed), giving time to read the correct answer.
class AnswerRevealCard extends StatelessWidget {
  const AnswerRevealCard({
    super.key,
    required this.answer,
    required this.outcome,
    required this.pointsDelta,
    required this.onNext,
  });

  final String answer;
  final QuestionOutcome? outcome;
  final int pointsDelta;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final isTimeout = outcome == QuestionOutcome.timeout;
    final badgeColor = isTimeout ? AppColors.wrong : AppColors.warning;
    final badgeBg = isTimeout ? AppColors.wrongSoft : AppColors.warningSoft;
    final badgeText = isTimeout
        ? 'SÜRE DOLDU • $pointsDelta PUAN'
        : 'TÜM HARFLER AÇILDI • 0 PUAN';
    final seconds = GameConstants.failedTransitionDuration.inSeconds;

    return Container(
      key: const Key('answer_reveal_card'),
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.gold.withValues(alpha: 0.8),
          width: 1.8,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: badgeColor.withValues(alpha: 0.7)),
            ),
            child: Text(
              badgeText,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: badgeColor,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'DOĞRU CEVAP',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            answer,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: AppColors.gold,
              letterSpacing: 1.2,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 10),
          Divider(color: AppColors.border.withValues(alpha: 0.7), height: 1),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  '$seconds sn sonra otomatik geçilecek',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              TextButton.icon(
                key: const Key('skip_reveal_button'),
                onPressed: onNext,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.gold,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                iconAlignment: IconAlignment.end,
                icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                label: const Text(
                  'Sonraki Soru',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
