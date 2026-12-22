// Colori delle 8 SCUOLE di magia (Q11-3, 08/12/2026): cornice delle carte degli
// incantesimi. Uguali in tutti gli stili, una serie per il tema scuro e una per il
// chiaro. Scelti con un programma: tra molti candidati, gli 8 più lontani tra loro
// simulando la visione normale, la protanopia, la deuteranopia e la tritanopia
// (ΔE CIEDE2000 ≥ 8 tra ogni coppia) e con contrasto ≥ 3 sulle card di ogni stile
// (test/school_colors_test.dart). Il NOME della scuola è sempre scritto sulla carta:
// il colore aiuta, non è l'unico segno.
// Se una scuola si confonde con un'altra: cambiare il suo colore qui e rifare il test.
import 'package:flutter/painting.dart';

/// Chiavi delle scuole come nei dati del compendio (data.school).
const List<String> spellSchools = [
  'abjuration',
  'conjuration',
  'divination',
  'enchantment',
  'evocation',
  'illusion',
  'necromancy',
  'transmutation',
];

const Map<String, Color> _dark = {
  'abjuration': Color(0xFF50A1F1),
  'conjuration': Color(0xFF12DEDE),
  'divination': Color(0xFFA1A1A1),
  'enchantment': Color(0xFFBB72AF),
  'evocation': Color(0xFFFF742E),
  'illusion': Color(0xFFEFEF3E),
  'necromancy': Color(0xFFB3E699),
  'transmutation': Color(0xFFFFAC05),
};

const Map<String, Color> _light = {
  'abjuration': Color(0xFF00699E),
  'conjuration': Color(0xFF134E3A),
  'divination': Color(0xFF6E6E6E),
  'enchantment': Color(0xFF7E205F),
  'evocation': Color(0xFFC74200),
  'illusion': Color(0xFF473C06),
  'necromancy': Color(0xFF0C924F),
  'transmutation': Color(0xFF78593A),
};

/// Colore della scuola; null se la voce non ha una scuola (es. condizioni).
Color? schoolColor(Object? school, {required bool light}) => (light ? _light : _dark)[school];
