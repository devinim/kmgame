import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/game_state.dart';

/// Animated in-viewport banner for wrong-answer quips, success alerts, and
/// timeout notifications.
class FeedbackBanner extends StatelessWidget {
  const FeedbackBanner({
    super.key,
    required this.message,
    this.compact = false,
  });

  final FeedbackMessage? message;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      child: message == null
          ? SizedBox(key: const ValueKey('empty_feedback'), height: compact ? 4 : 8)
          : _BannerContent(
              key: ValueKey('${message!.tone.name}_${message!.text}'),
              message: message!,
              compact: compact,
            ),
    );
  }
}

class _BannerContent extends StatelessWidget {
  const _BannerContent({
    super.key,
    required this.message,
    this.compact = false,
  });

  final FeedbackMessage message;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color border;
    final Color fg;
    final IconData icon;

    switch (message.tone) {
      case FeedbackTone.success:
        bg = AppColors.correctSoft;
        border = AppColors.correct;
        fg = const Color(0xFF86EFAC);
        icon = Icons.check_circle_rounded;
      case FeedbackTone.error:
        bg = AppColors.wrongSoft;
        border = AppColors.wrong;
        fg = const Color(0xFFFCA5A5);
        icon = Icons.error_outline_rounded;
      case FeedbackTone.warning:
        bg = AppColors.warningSoft;
        border = AppColors.warning;
        fg = const Color(0xFFFDBA74);
        icon = Icons.info_outline_rounded;
      case FeedbackTone.info:
        bg = AppColors.surfaceElevated;
        border = AppColors.border;
        fg = AppColors.textPrimary;
        icon = Icons.lightbulb_outline_rounded;
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 12 : 14,
        vertical: compact ? 8 : 12,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border.withValues(alpha: 0.75)),
      ),
      child: Row(
        children: [
          Icon(icon, color: fg, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message.text,
              style: TextStyle(
                fontSize: compact ? 13 : 14,
                fontWeight: FontWeight.w600,
                color: fg,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
