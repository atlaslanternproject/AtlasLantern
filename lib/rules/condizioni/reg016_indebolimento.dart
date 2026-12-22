// REG016 — Indebolimento (cartella: condizioni).
// Regola: −2 per livello a ogni tiro d20; al livello 6 si muore; un riposo lungo toglie un livello.
// Fonte: SRD 5.2.1 p. 182 (inglese).
// Esempio: livello 3 → −6 ai d20.
// Test: test/rules/condizioni/reg016_indebolimento_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg016Info = RuleInfo(code: 'REG016', folder: 'condizioni', file: 'reg016_indebolimento', srdPage: 182);

/// Indebolimento 2024: −2 × livello ai d20.
int exhaustionD20Penalty(int level) => -2 * level;

/// Al livello 6 si muore.
bool exhaustionIsDeath(int level) => level >= 6;
