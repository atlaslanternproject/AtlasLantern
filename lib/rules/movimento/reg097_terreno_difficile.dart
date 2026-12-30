// REG097 — Terreno difficile (cartella: movimento).
// Regola: in Terreno difficile ogni metro di movimento costa 1 metro in più; non si somma con sé stesso (o lo è o non lo è). È difficile uno spazio con: una creatura non Minuscola che non è tua alleata, mobili della tua taglia o più grandi, neve alta, ghiaccio, macerie o sottobosco, liquido fra lo stinco e la vita, un passaggio stretto per una taglia più piccola, una pendenza di 20 gradi o più. Strisciare, scalare e nuotare aggiungono un altro metro per metro (REG098, REG099).
// Fonte: SRD 5.2.1 p. 181 (inglese).
// Esempio: 1,5 m in Terreno difficile costano 3 m.
// Test: test/rules/movimento/reg097_terreno_difficile_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg097Info = RuleInfo(code: 'REG097', folder: 'movimento', file: 'reg097_terreno_difficile', srdPage: 181);

/// Costo in piedi di [feet] di movimento: +1 piede per piede in Terreno difficile e +1 per
/// [slowMode] (strisciare, o scalare/nuotare senza la velocità apposita).
int movementCost(int feet, {bool difficult = false, bool slowMode = false}) =>
    feet * (1 + (difficult ? 1 : 0) + (slowMode ? 1 : 0));
