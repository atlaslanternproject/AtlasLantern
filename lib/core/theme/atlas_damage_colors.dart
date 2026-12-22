// Colori dei 13 TIPI DI DANNO (F1, 09/12/2026): simbolo e cornice delle voci DMG.
// Come le scuole di magia: uguali in tutti gli stili, una serie per il tema scuro e una
// per il chiaro. Scelti con un programma: contrasto ≥ 4,5 (anche come testo) sulle card
// di ogni stile, in tutte le tavolozze per il daltonismo e con l'alto contrasto, e
// ΔE ≥ 11 tra ogni coppia in visione normale (test/damage_colors_test.dart).
// Il colore non è mai l'unico segno: c'è sempre il simbolo (damage_symbol.dart) e il nome.
// Se un colore si confonde o non si legge: cambiarlo qui e rifare il test.
import 'package:flutter/painting.dart';

/// Chiavi = data.code delle voci DMG (uguali a Dmg.name in lib/rules/danni/dmg.dart).
const Map<String, Color> _dark = {
  'acid': Color(0xFFB5E61D),
  'bludgeoning': Color(0xFFC8A27A),
  'cold': Color(0xFF8FD8FF),
  'fire': Color(0xFFFF7A4D),
  'force': Color(0xFFD98CFF),
  'lightning': Color(0xFFFFE14D),
  'necrotic': Color(0xFFB8A9D9),
  'piercing': Color(0xFFD0D6DC),
  'poison': Color(0xFF5EE08A),
  'psychic': Color(0xFFFF8FD1),
  'radiant': Color(0xFFFFB547),
  'slashing': Color(0xFFFF9A9A),
  'thunder': Color(0xFF8FA8FF),
};

const Map<String, Color> _light = {
  'acid': Color(0xFF4F6E00),
  'bludgeoning': Color(0xFF6B4A3A),
  'cold': Color(0xFF005F8F),
  'fire': Color(0xFFB33A00),
  'force': Color(0xFF7A2DA6),
  'lightning': Color(0xFF6E5A00),
  'necrotic': Color(0xFF4E4466),
  'piercing': Color(0xFF4F5A64),
  'poison': Color(0xFF00754F),
  'psychic': Color(0xFFA3226E),
  'radiant': Color(0xFF946200),
  'slashing': Color(0xFF9E1F1F),
  'thunder': Color(0xFF2F45A8),
};

/// Codici dei tipi di danno con un colore (per i test).
List<String> get damageColorCodes => _dark.keys.toList();

/// Colore del tipo di danno; null se il codice non è un tipo di danno.
Color? damageColor(Object? code, {required bool light}) => (light ? _light : _dark)[code];
