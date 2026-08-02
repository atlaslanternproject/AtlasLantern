import 'package:flutter/material.dart';
import '../common/dice_colors.dart';
import '../common/dice_theme.dart';
class D20Painter extends CustomPainter {
  const D20Painter({
    required this.value,
    this.rotation = 0,
    this.selected = false,
  });
  final int value;
  final double rotation;
  final bool selected;
  @override
  void paint(
    Canvas canvas,
    Size size,
  ) {
    final center = Offset(
      size.width / 2,
      size.height / 2,
    );
    final scale = size.width * 0.32;
    final top = Offset(
      center.dx,
      center.dy - scale,
    );
    final left = Offset(
      center.dx - scale,
      center.dy + scale * 0.45,
    );
    final right = Offset(
      center.dx + scale,
      center.dy + scale * 0.45,
    );
    final bottom = Offset(
      center.dx,
      center.dy + scale * 1.15,
    );
    final backBottom = Offset(
      bottom.dx,
      bottom.dy + 12,
    );
    final backLeft = Offset(
      left.dx,
      left.dy + 12,
    );
    final backRight = Offset(
      right.dx,
      right.dy + 12,
    );
    final shadowPath = Path()
      ..moveTo(
        backLeft.dx,
        backLeft.dy,
      )
      ..lineTo(
        backBottom.dx,
        backBottom.dy,
      )
      ..lineTo(
        backRight.dx,
        backRight.dy,
      )
      ..close();
    canvas.drawShadow(
      shadowPath,
      DiceColors.shadow,
      20,
      true,
    );
    // LATO SINISTRO DEL DADO
    final leftFace = Path()
      ..moveTo(
        top.dx,
        top.dy,
      )
      ..lineTo(
        left.dx,
        left.dy,
      )
      ..lineTo(
        bottom.dx,
        bottom.dy,
      )
      ..close();
    final leftPaint = Paint()
      ..shader = const LinearGradient(
        colors: [
          DiceColors.frostMid,
          DiceColors.frostDark,
        ],
      ).createShader(
        Rect.fromPoints(
          top,
          bottom,
        ),
      );
    canvas.drawPath(
      leftFace,
      leftPaint,
    );
    // LATO DESTRO DEL DADO
    final rightFace = Path()
      ..moveTo(
        top.dx,
        top.dy,
      )
      ..lineTo(
        right.dx,
        right.dy,
      )
      ..lineTo(
        bottom.dx,
        bottom.dy,
      )
      ..close();
    final rightPaint = Paint()
      ..shader = const LinearGradient(
        colors: [
          DiceColors.frostLight,
          DiceColors.frostMid,
        ],
      ).createShader(
        Rect.fromPoints(
          top,
          bottom,
        ),
      );
    canvas.drawPath(
      rightFace,
      rightPaint,
    );
    // FACCIA CENTRALE
    final centerFace = Path()
      ..moveTo(
        top.dx,
        top.dy,
      )
      ..lineTo(
        right.dx,
        right.dy,
      )
      ..lineTo(
        bottom.dx,
        bottom.dy,
      )
      ..lineTo(
        left.dx,
        left.dy,
      )
      ..close();
    final bodyPaint = Paint()
      ..shader =
          DiceTheme.frostGradient.createShader(
        Rect.fromCenter(
          center: center,
          width: size.width,
          height: size.height,
        ),
      );
    canvas.drawPath(
      centerFace,
      bodyPaint,
    );
    // BORDI ORO
    final goldPaint = Paint()
      ..shader =
          DiceTheme.goldGradient.createShader(
        Rect.fromCenter(
          center: center,
          width: size.width,
          height: size.height,
        ),
      )
      ..style =
          PaintingStyle.stroke
      ..strokeWidth = 5;
    canvas.drawPath(
      centerFace,
      goldPaint,
    );
    // RIFLESSO CRISTALLO
    final reflection = Paint()
      ..color =
          DiceColors.crystalReflection;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(
          center.dx - scale * .25,
          center.dy - scale * .3,
        ),
        width: scale * .65,
        height: scale * .22,
      ),
      reflection,
    );
    // GLOW SELEZIONE
    if (selected) {
      final glow = Paint()
        ..color =
            DiceColors.selected.withValues(
          alpha: .35,
        )
        ..maskFilter =
            const MaskFilter.blur(
          BlurStyle.normal,
          25,
        );
      canvas.drawPath(
        centerFace,
        glow,
      );
    }
    // NUMERO
    final text = TextPainter(
      text: TextSpan(
        text: value.toString(),
        style:
            DiceTheme.engravedNumberStyle,
      ),
      textDirection:
          TextDirection.ltr,
    );
    text.layout();
    text.paint(
      canvas,
      Offset(
        center.dx -
            text.width / 2,
        center.dy -
            text.height / 2,
      ),
    );
  }
  @override
  bool shouldRepaint(
    covariant D20Painter oldDelegate,
  ) {
    return oldDelegate.value != value ||
        oldDelegate.rotation != rotation ||
        oldDelegate.selected != selected;
  }
}