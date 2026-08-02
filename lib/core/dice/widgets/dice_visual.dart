import 'package:flutter/material.dart';
import '../d20/d20_widget.dart';
import '../dice_type.dart';
class DiceVisual extends StatelessWidget {
  const DiceVisual({
    super.key,
    required this.type,
    this.value = 20,
    this.size = 150,
    this.rotation = 0,
    this.selected = false,
  });
  final DiceType type;
  final int value;
  final double size;
  final double rotation;
  final bool selected;
  @override
  Widget build(BuildContext context) {
    switch (type) {
      case DiceType.d20:
        return D20Widget(
          value: value,
          size: size,
          rotation: rotation,
          selected: selected,
        );
      default:
        return SizedBox(
          width: size,
          height: size,
          child: const Center(
            child: Icon(
              Icons.lock_outline,
              color: Color(0xffD4AF37),
              size: 40,
            ),
          ),
        );
    }
  }
}