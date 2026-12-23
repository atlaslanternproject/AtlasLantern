// REG048 — Armatura e Furtività (cartella: equipaggiamento).
// Regola: se la tabella indica "Svantaggio" nella colonna Furtività, chi indossa l'armatura
//   ha svantaggio alle prove di Destrezza (Furtività). Vale anche con l'addestramento.
// Fonte: SRD 5.2.1 p. 92 (inglese), "Stealth".
// Esempio: Corazza a scaglie → svantaggio a Furtività; Giaco di maglia → tiro normale.
// Test: test/rules/equipaggiamento/reg048_furtivita_armatura_test.dart. Solo Dart puro.
import '../base/rule_info.dart';
import '../tiri/reg004_vantaggio_svantaggio.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg048Info =
    RuleInfo(code: 'REG048', folder: 'equipaggiamento', file: 'reg048_furtivita_armatura', srdPage: 92);

/// Fonti di svantaggio alla Furtività date dall'armatura (0 o 1), da unire alle altre (REG004).
int armorStealthDisadvantageSources({required bool stealthDisadvantage}) => stealthDisadvantage ? 1 : 0;

/// Modalità del tiro di Furtività se l'armatura è l'unica fonte.
RollMode armorStealthMode({required bool stealthDisadvantage}) =>
    stealthDisadvantage ? RollMode.disadvantage : RollMode.normal;
