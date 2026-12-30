// REG106 — Velocità e velocità speciali (cartella: movimento).
// Regola: con più velocità scegli quale usare e puoi cambiarla durante il movimento: sottrai la distanza già percorsa dalla nuova velocità; il risultato è quanto puoi ancora muoverti (0 o meno: non puoi usarla). Se un effetto aumenta o riduce la Velocità, le velocità speciali cambiano allo stesso modo.
// Fonte: SRD 5.2.1 p. 188 (inglese).
// Esempio: Velocità 30 e volare 40: voli 10, cammini 10, poi voli ancora 20.
// Test: test/rules/movimento/reg106_velocita_speciali_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg106Info = RuleInfo(code: 'REG106', folder: 'movimento', file: 'reg106_velocita_speciali', srdPage: 188);

/// Movimento ancora disponibile passando alla velocità [newSpeedFt] dopo [movedFt] piedi (min 0).
int remainingAfterSwitch(int newSpeedFt, int movedFt) => newSpeedFt - movedFt < 0 ? 0 : newSpeedFt - movedFt;
