// REG115 — Soffocamento (cartella: pericoli).
// Regola: trattieni il fiato per 1 + modificatore di Costituzione minuti (minimo 30 secondi).
// Finita l'aria, o se soffochi, prendi 1 livello di Indebolimento alla fine di ogni tuo turno.
// Quando torni a respirare togli tutti i livelli presi soffocando.
// Fonte: SRD 5.2.1 p. 189 (inglese).
// Esempio: Costituzione +2 → 3 minuti; Costituzione −1 → 30 secondi.
// Test: test/rules/pericoli/reg115_soffocamento_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg115Info = RuleInfo(code: 'REG115', folder: 'pericoli', file: 'reg115_soffocamento', srdPage: 189);

/// Secondi di fiato trattenuto: (1 + mod. Costituzione) minuti, minimo 30 secondi.
int breathHoldSeconds(int conMod) {
  final s = (1 + conMod) * 60;
  return s < 30 ? 30 : s;
}

/// Livelli di Indebolimento dopo [turns] turni senza aria.
int suffocationExhaustion(int turns) => turns < 0 ? 0 : turns;
