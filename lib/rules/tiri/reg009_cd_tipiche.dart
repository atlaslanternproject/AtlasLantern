// REG009 — Classi Difficoltà tipiche (cartella: tiri).
// Regola: molto facile 5, facile 10, media 15, difficile 20, molto difficile 25, quasi impossibile
//   30 (solo un aiuto: la CD la sceglie il DM).
// Fonte: SRD 5.2.1 p. 7 (inglese).
// Esempio: media → 15.
// Test: test/rules/tiri/reg009_cd_tipiche_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg009Info = RuleInfo(code: 'REG009', folder: 'tiri', file: 'reg009_cd_tipiche', srdPage: 7);

/// CD indicative (solo un aiuto per il DM, che sceglie sempre lui).
const Map<String, int> typicalDifficultyClasses = {
  'very_easy': 5,
  'easy': 10,
  'medium': 15,
  'hard': 20,
  'very_hard': 25,
  'nearly_impossible': 30,
};

/// Limiti della CD nel selettore.
const int minDc = 5;
const int maxDc = 30;
