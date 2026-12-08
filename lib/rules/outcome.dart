// MOTORE DI BASE — successo e fallimento (D&D 2024).
// Verificato sull'SRD 5.2 (08/12/2026, "Playing the Game" → "Rolling 20 or 1",
// glossario "Critical Hit"):
// - successo se totale ≥ CD (prove, tiri salvezza) o ≥ CA (attacchi): uguale = successo;
// - SOLO tiri per colpire: 20 naturale colpisce sempre ed è un colpo critico;
//   1 naturale manca sempre;
// - prove di caratteristica e tiri salvezza: 1 e 20 naturali NON hanno effetti
//   automatici (i tiri contro la morte sono a parte: hit_points.dart).
// La CD la sceglie il DM (l'app non la decide) e può NASCONDERLA: allora a
// schermo solo "Successo/Fallimento", senza numeri. Il DM ha l'ultima parola:
// [OutcomeResult.withDmOverride]. Solo Dart puro.
import 'd20_test.dart';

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
