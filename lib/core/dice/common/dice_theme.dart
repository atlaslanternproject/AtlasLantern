import 'package:flutter/material.dart';
import 'dice_colors.dart';
class DiceTheme {
  DiceTheme._();
  static const Gradient frostGradient =
      LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          DiceColors.frostLight,
          DiceColors.frostMid,
          DiceColors.frostDark,
        ],
      );
  static const TextStyle numberStyle =
      TextStyle(
        color: DiceColors.atlasGold,
        fontWeight: FontWeight.bold,
        fontSize: 44,
      );
}