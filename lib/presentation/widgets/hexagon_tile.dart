import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/game_state.dart';

/// Paints a pointed-top regular hexagon with fill and crisp border.
class HexagonPainter extends CustomPainter {
  const HexagonPainter({
    required this.fillColor,
    required this.borderColor,
    this.borderWidth = 2.0,
  });

  final Color fillColor;
  final Color borderColor;
  final double borderWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final inset = borderWidth / 2;

    final path = Path()
      ..moveTo(w / 2, inset)
      ..lineTo(w - inset, h * 0.25)
      ..lineTo(w - inset, h * 0.75)
      ..lineTo(w / 2, h - inset)
      ..lineTo(inset, h * 0.75)
      ..lineTo(inset, h * 0.25)
      ..close();

    final fillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant HexagonPainter oldDelegate) {
    return oldDelegate.fillColor != fillColor ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.borderWidth != borderWidth;
  }
}

/// Single letter cell rendered inside a custom hexagon.
class HexagonTile extends StatelessWidget {
  const HexagonTile({
    super.key,
    required this.width,
    required this.height,
    required this.letter,
    required this.status,
    required this.isRevealed,
    this.isActiveCursor = false,
  });

  final double width;
  final double height;
  final String letter;
  final HexagonStatus status;
  final bool isRevealed;
  final bool isActiveCursor;

  @override
  Widget build(BuildContext context) {
    final Color fillColor;
    final Color borderColor;
    final Color textColor;
    double borderWidth = 1.8;

    switch (status) {
      case HexagonStatus.correct:
        fillColor = AppColors.correctSoft;
        borderColor = AppColors.correct;
        textColor = const Color(0xFFDCFCE7);
        borderWidth = 2.2;
      case HexagonStatus.wrong:
        fillColor = AppColors.wrongSoft;
        borderColor = AppColors.wrong;
        textColor = const Color(0xFFFEE2E2);
        borderWidth = 2.2;
      case HexagonStatus.revealed:
        fillColor = AppColors.warningSoft;
        borderColor = AppColors.gold;
        textColor = AppColors.textPrimary;
        borderWidth = 2.3;
      case HexagonStatus.neutral:
        if (isActiveCursor) {
          fillColor = AppColors.surfaceElevated;
          borderColor = AppColors.gold;
          textColor = AppColors.textPrimary;
          borderWidth = 2.4;
        } else if (isRevealed) {
          fillColor = AppColors.goldSoft;
          borderColor = AppColors.gold.withValues(alpha: 0.85);
          textColor = AppColors.gold;
          borderWidth = 1.9;
        } else {
          fillColor = AppColors.surface;
          borderColor = AppColors.border;
          textColor = AppColors.textPrimary;
        }
    }

    final fontSize = (width * 0.44).clamp(13.0, 26.0);

    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: HexagonPainter(
          fillColor: fillColor,
          borderColor: borderColor,
          borderWidth: borderWidth,
        ),
        child: Center(
          child: Text(
            letter,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w800,
              color: textColor,
              height: 1.0,
            ),
          ),
        ),
      ),
    );
  }
}
