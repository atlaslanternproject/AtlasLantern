// REG015 — Velocità con le condizioni (cartella: condizioni).
// Regola: alcune condizioni portano la Velocità a 0; l'Indebolimento toglie 1,5 m (5 piedi) per
//   livello; mai sotto 0.
// Fonte: SRD 5.2.1 p. 189 (inglese).
// Esempio: 9 m (30 piedi) con Indebolimento 2 → 6 m (20 piedi).
// Test: test/rules/condizioni/reg015_velocita_condizioni_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg015Info = RuleInfo(code: 'REG015', folder: 'condizioni', file: 'reg015_velocita_condizioni', srdPage: 189);

/// Velocità in piedi con condizioni e Indebolimento (mai sotto 0).
int speedWithConditions(int baseFeet, Set<String> fx, {int exhaustionLevel = 0}) {
  if (fx.contains('speed.zero')) return 0;
  final v = baseFeet - 5 * exhaustionLevel;
  return v < 0 ? 0 : v;
}
