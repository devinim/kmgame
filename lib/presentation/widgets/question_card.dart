import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/question.dart';

/// Displays the primary question text prominently with stacked secondary hints.
class QuestionCard extends StatelessWidget {
  const QuestionCard({
    super.key,
    required this.question,
    this.compact = false,
  });

  final Question question;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final hints = question.hints;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 14 : 20,
        vertical: compact ? 12 : 22,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${question.letterCount} Harfli',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? 8 : 14),
          Text(
            question.question,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: compact ? 17 : 21,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              height: compact ? 1.3 : 1.38,
            ),
          ),
          if (hints.isNotEmpty) ...[
            SizedBox(height: compact ? 8 : 16),
            Divider(color: AppColors.border.withValues(alpha: 0.7), height: 1),
            SizedBox(height: compact ? 8 : 12),
            ...hints.map(
              (hint) => Padding(
                padding: EdgeInsets.only(bottom: compact ? 2 : 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(top: compact ? 2 : 3),
                      child: const Icon(
                        Icons.chevron_right_rounded,
                        size: 15,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(width: 2),
                    Flexible(
                      child: Text(
                        hint,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: compact ? 12.5 : 13.5,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
