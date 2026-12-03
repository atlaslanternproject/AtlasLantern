// Sfumature e stile dei numeri dei dadi (cristallo, bordo oro).
// Dadi: modulo da riordinare nel "Riordino dadi" (qui solo commenti).
import 'package:flutter/material.dart';
import 'dice_colors.dart';
class DiceTheme {
  DiceTheme._();
  // =====================================================
  // CRYSTAL MATERIAL
  // =====================================================
  static const Gradient frostGradient =
      LinearGradient(
        begin:
            Alignment.topLeft,
        end:
            Alignment.bottomRight,
        colors: [
          DiceColors.frostLight,
          DiceColors.frostMid,
          DiceColors.frostDark,
        ],
      );
  // =====================================================
  // GOLD EDGE MATERIAL
  // =====================================================
  static const Gradient goldGradient =
      LinearGradient(
        begin:
            Alignment.topLeft,
        end:
            Alignment.bottomRight,
        colors: [
          DiceColors.goldLight,
          DiceColors.atlasGold,
          DiceColors.goldDark,
        ],
      );
  // =====================================================
  // NUMBER STYLE
  // =====================================================
  static const TextStyle numberStyle =
      TextStyle(
        color:
            DiceColors.atlasGold,
        fontWeight:
            FontWeight.bold,
        fontSize:
            44,
        shadows: [
          Shadow(
            color:
                DiceColors.goldDark,
            blurRadius:
                6,
            offset:
                Offset(
                  0,
                  2,
                ),
          ),
        ],
      );
  // =====================================================
  // ENGRAVED NUMBER STYLE
  // =====================================================
  static const TextStyle engravedNumberStyle =
      TextStyle(
        color:
            DiceColors.goldLight,
        fontWeight:
            FontWeight.w900,
        fontSize:
            46,
        shadows: [
          Shadow(
            color:
                DiceColors.goldDark,
            blurRadius:
                8,
          ),
        ],
      );
}