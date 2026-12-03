// Colori dei materiali dei dadi (cristallo, oro).
// Nota: colori scritti qui e non nel tema; da portare nei token nel Riordino dadi.
// Dadi: modulo da riordinare nel "Riordino dadi" (qui solo commenti).
import 'package:flutter/material.dart';
class DiceColors {
  DiceColors._();
  // =====================================================
  // CRYSTAL FROST MATERIAL
  // =====================================================
  /// Luce del cristallo
  static const Color frostLight =
      Color(0xFFF4FCFF);
  /// Corpo principale ghiaccio
  static const Color frostMid =
      Color(0xFFB9DDF2);
  /// Ombra interna cristallo
  static const Color frostDark =
      Color(0xFF6E9FC4);
  // =====================================================
  // ATLAS GOLD MATERIAL
  // =====================================================
  /// Oro ombra
  static const Color goldDark =
      Color(0xFF8A6418);
  /// Oro principale
  static const Color atlasGold =
      Color(0xFFD4AF37);
  /// Riflesso oro
  static const Color goldLight =
      Color(0xFFFFE8A3);
  // =====================================================
  // MAGIC ENERGY
  // =====================================================
  /// Glow selezione
  static const Color selected =
      Color(0xFF4BA0EE);
  /// Energia critica
  static const Color criticalGlow =
      Color(0xFF61B8FF);
  // =====================================================
  // EFFECTS
  // =====================================================
  /// Crepe / dettagli
  static const Color crack =
      Color(0xFF8A909A);
  /// Ombra generale
  static const Color shadow =
      Color(0xAA000000);
  // =====================================================
  // INTERNAL CRYSTAL LIGHT
  // =====================================================
  /// Riflesso bianco
  static const Color crystalReflection =
      Color(0x99FFFFFF);
  /// Riflesso azzurro interno
  static const Color crystalBlue =
      Color(0x5561B8FF);
}