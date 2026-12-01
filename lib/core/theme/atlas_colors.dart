// Valori di base del tema SCURO di Atlas. NON usarli direttamente nei widget:
// i widget usano context.atlas (atlas_palette.dart), che cambia con il tema.
// Qui restano solo come sorgente della palette scura.
import 'package:flutter/material.dart';

class AtlasColors {
  AtlasColors._();
  static const background = Color(0xFF071321);
  static const backgroundSecondary = Color(0xFF092551);
  static const primary = Color(0xFF4BA0EE);
  static const card = Color(0x08FFFFFF);
  static const border = Color(0x22FFFFFF);
  static const success = Color(0xFF3DBE6C);
  static const error = Color(0xFFE25555);
}
