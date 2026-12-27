import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Action row holding the "Harf Al" and dynamic "Harf mi almıştık?" buttons.
class HelperButtons extends StatelessWidget {
  const HelperButtons({
    super.key,
    required this.canTakeLetter,
    required this.onTakeLetter,
    required this.canUseBonusHint,
    required this.bonusHintLabel,
    required this.bonusHintsRemaining,
    required this.onUseBonusHint,
    this.compact = false,
  });

  final bool canTakeLetter;
  final VoidCallback onTakeLetter;
  final bool canUseBonusHint;
  final String bonusHintLabel;
  final int bonusHintsRemaining;
  final VoidCallback onUseBonusHint;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 4,
          child: OutlinedButton.icon(
            key: const Key('take_letter_button'),
            onPressed: canTakeLetter ? onTakeLetter : null,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.gold,
              disabledForegroundColor: AppColors.textMuted,
              side: BorderSide(
                color: canTakeLetter
                    ? AppColors.gold.withValues(alpha: 0.75)
                    : AppColors.border.withValues(alpha: 0.5),
                width: 1.5,
              ),
              padding: EdgeInsets.symmetric(
                horizontal: 12,
                vertical: compact ? 8 : 14,
              ),
            ),
            icon: const Icon(Icons.lightbulb_outline_rounded, size: 18),
            label: const Text(
              'Harf Al',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 6,
          child: OutlinedButton(
            key: const Key('bonus_hint_button'),
            onPressed: canUseBonusHint ? onUseBonusHint : null,
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF38BDF8),
              disabledForegroundColor: AppColors.textMuted,
              side: BorderSide(
                color: canUseBonusHint
                    ? const Color(0xFF38BDF8).withValues(alpha: 0.75)
                    : AppColors.border.withValues(alpha: 0.5),
                width: 1.5,
              ),
              padding: EdgeInsets.symmetric(
                horizontal: 10,
                vertical: compact ? 8 : 12,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  bonusHintLabel,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Kalan hak: $bonusHintsRemaining / 2',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: canUseBonusHint
                        ? const Color(0xFF7DD3FC)
                        : AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
