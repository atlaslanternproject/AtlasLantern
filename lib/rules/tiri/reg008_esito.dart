// REG008 — Esito: successo, fallimento, 20 e 1 naturali (cartella: tiri).
// Regola: successo se totale ≥ CD (o CA); solo negli attacchi il 20 naturale colpisce sempre
//   (critico) e l'1 naturale manca sempre. La CD la sceglie il DM, che può nasconderla e ha
//   l'ultima parola.
// Fonte: SRD 5.2.1 p. 8 (inglese).
// Esempio: prova 15 contro CD 15 → successo · attacco con 20 naturale contro CA 30 → colpo critico.
// Test: test/rules/tiri/reg008_esito_test.dart. Solo Dart puro.
import '../base/rule_info.dart';
import 'reg007_test_d20.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg008Info = RuleInfo(code: 'REG008', folder: 'tiri', file: 'reg008_esito', srdPage: 8);

enum Outcome { success, failure, criticalHit, automaticMiss }

class OutcomeResult {
  const OutcomeResult({
    required this.outcome,
    required this.target,
    this.targetHidden = false,
    this.dmOverride = false,
  });

  final Outcome outcome;

  /// CD o CA.
  final int target;

  /// true = il DM ha nascosto la CD: non mostrare i numeri.
  final bool targetHidden;

  /// true = esito deciso dal DM al posto del calcolo.
  final bool dmOverride;

  bool get isSuccess => outcome == Outcome.success || outcome == Outcome.criticalHit;

  OutcomeResult withDmOverride(bool success) => OutcomeResult(
        outcome: success ? Outcome.success : Outcome.failure,
        target: target,
        targetHidden: targetHidden,
        dmOverride: true,
      );
}

OutcomeResult resolveOutcome({
  required D20TestKind kind,
  required int natural,
  required int total,
  required int target,
  bool targetHidden = false,
}) {
  Outcome o;
  if (kind == D20TestKind.attack && natural == 20) {
    o = Outcome.criticalHit;
  } else if (kind == D20TestKind.attack && natural == 1) {
    o = Outcome.automaticMiss;
  } else {
    o = total >= target ? Outcome.success : Outcome.failure;
  }
  return OutcomeResult(outcome: o, target: target, targetHidden: targetHidden);
}
