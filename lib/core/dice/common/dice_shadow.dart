// Ombre dei dadi: normale e selezionato.
// Dadi: modulo da riordinare nel "Riordino dadi" (qui solo commenti).
import 'package:flutter/material.dart';
class DiceShadow {
  DiceShadow._();
  static List<BoxShadow> normal = [
    const BoxShadow(
      color: Color(0x44000000),
      blurRadius: 16,
      spreadRadius: 2,
      offset: Offset(0, 8),
    ),
  ];
  static List<BoxShadow> selected = [
    const BoxShadow(
      color: Color(0x663F8CFF),
      blurRadius: 28,
      spreadRadius: 4,
      offset: Offset(0, 0),
    ),
  ];
  static List<BoxShadow> critical = [
    const BoxShadow(
      color: Color(0x8861B8FF),
      blurRadius: 40,
      spreadRadius: 10,
      offset: Offset(0, 0),
    ),
  ];
}