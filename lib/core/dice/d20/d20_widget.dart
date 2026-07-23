import 'package:flutter/material.dart';
import 'd20_painter.dart';
class D20Widget extends StatelessWidget {
  const D20Widget({
    super.key,
    required this.value,
    this.size = 180,
  });
  final int value;
  final double size;
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: D20Painter(
          value: value,
        ),
      ),
    );
  }
}