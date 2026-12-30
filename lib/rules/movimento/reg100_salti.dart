// REG100 — Salto in lungo e in alto (cartella: movimento).
// Regola: salto in lungo: fino al punteggio di Forza in piedi con almeno 3 m di rincorsa, metà da fermo. Salto in alto: 3 + modificatore di Forza piedi (minimo 0) con rincorsa, metà da fermo. Ogni metro saltato costa un metro di movimento. Atterrare in Terreno difficile: Destrezza (Acrobazia) CD 10 o Prono. Ostacolo basso (fino a un quarto del salto): Forza (Atletica) CD 10 se il DM lo chiede. Nel salto in alto arrivi con le mani fino all'altezza del salto più una volta e mezza la tua altezza.
// Fonte: SRD 5.2.1 p. 184 (inglese).
// Esempio: Forza 15: in lungo 15 piedi (4,5 m), da fermo 7; in alto 5 piedi (1,5 m).
// Test: test/rules/movimento/reg100_salti_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg100Info = RuleInfo(code: 'REG100', folder: 'movimento', file: 'reg100_salti', srdPage: 184);

/// CD per atterrare in Terreno difficile o superare un ostacolo basso.
const int jumpCheckDc = 10;

/// Salto in lungo in piedi: Forza con rincorsa (almeno 10 piedi), metà da fermo (per difetto).
int longJumpFt(int strengthScore, {bool runningStart = true}) =>
    runningStart ? strengthScore : strengthScore ~/ 2;

/// Salto in alto in piedi: 3 + modificatore di Forza (minimo 0), metà da fermo (per difetto).
int highJumpFt(int strMod, {bool runningStart = true}) {
  final full = 3 + strMod < 0 ? 0 : 3 + strMod;
  return runningStart ? full : full ~/ 2;
}
