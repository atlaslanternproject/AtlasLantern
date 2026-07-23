import 'dart:math';
import 'package:flutter/material.dart';
import '../common/dice_colors.dart';
import '../common/dice_theme.dart';
class D20Painter extends CustomPainter {
  const D20Painter({
    required this.value,
  });
  final int value;
  @override
  void paint(
    Canvas canvas,
    Size size,
  ) {
    final center = Offset(
      size.width / 2,
      size.height / 2,
    );
    final radius = size.width * .38;
    final path = Path();
    const sides = 10;
    for (int i = 0; i < sides; i++) {
      final angle =
          (2 * pi * i / sides) - pi / 2;
      final point = Offset(
        center.dx + radius * cos(angle),
        center.dy + radius * sin(angle),
      );
      if (i == 0) {
        path.moveTo(
          point.dx,
          point.dy,
        );
      } else {
        path.lineTo(
          point.dx,
          point.dy,
        );
      }
    }
    path.close();
    canvas.drawShadow(
      path,
      DiceColors.shadow,
      12,
      true,
    );
    final fill =
        Paint()
          ..shader = DiceTheme.frostGradient.createShader(
            Rect.fromCircle(
              center: center,
              radius: radius,
            ),
          );
    canvas.drawPath(
      path,
      fill,
    );
    final border =
        Paint()
          ..color = DiceColors.atlasGold
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4;
    canvas.drawPath(
      path,
      border,
    );
    final highlight =
        Paint()
          ..color = Colors.white.withValues(
            alpha: .18,
          );
    canvas.drawLine(
      Offset(
        center.dx - radius * .55,
        center.dy - radius * .45,
      ),
      Offset(
        center.dx + radius * .35,
        center.dy - radius * .65,
      ),
      highlight,
    );
    final tp = TextPainter(
      text: TextSpan(
        text: value.toString(),
        style: DiceTheme.numberStyle,
      ),
      textDirection: TextDirection.ltr,
    );
    tp.layout();
    tp.paint(
      canvas,
      Offset(
        center.dx - tp.width / 2,
        center.dy - tp.height / 2,
      ),
    );
  }
  @override
  bool shouldRepaint(
    covariant D20Painter oldDelegate,
  ) {
    return oldDelegate.value != value;
  }
}