// Sceglie il disegno giusto per il tipo di dado (d4...d20).
// Dadi: modulo da riordinare nel "Riordino dadi" (qui solo commenti).
import 'package:flutter/material.dart';
import '../../theme/atlas_palette.dart';
import '../d4/d4_widget.dart';
import '../d6/d6_widget.dart';
import '../d8/d8_widget.dart';
import '../d10/d10_widget.dart';
import '../d12/d12_widget.dart';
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
      case DiceType.d4:
        return D4Widget(
          value: value,
          size: size,
          rotation: rotation,
          selected: selected,
        );
      case DiceType.d6:
        return D6Widget(
          value: value,
          size: size,
          rotation: rotation,
          selected: selected,
        );
      case DiceType.d8:
        return D8Widget(
          value: value,
          size: size,
          rotation: rotation,
          selected: selected,
        );
      case DiceType.d10:
        return D10Widget(
          value: value,
          size: size,
          rotation: rotation,
          selected: selected,
        );
      case DiceType.d12:
        return D12Widget(
          value: value,
          size: size,
          rotation: rotation,
          selected: selected,
        );
      case DiceType.d20:
        return D20Widget(
          value: value,
          size: size,
          rotation: rotation,
          selected: selected,
        );
      case DiceType.d3:
      case DiceType.d100:
        return SizedBox(
          width: size,
          height: size,
          child: Center(
            child: Icon(
              Icons.lock_outline,
              color: context.atlas.gold,
              size: 40,
            ),
          ),
        );
    }
  }
}