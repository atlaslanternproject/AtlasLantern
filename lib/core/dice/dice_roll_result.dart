// Risultato di un tiro: dado, numero naturale, modificatore, totale; critico e fallimento.
// Dal Motore di base (08/12/2026): anche tutti i d20 tirati (vantaggio/svantaggio),
// la CD facoltativa e se il DM l'ha nascosta. L'esito si calcola in lib/rules/.
import '../../rules/advantage.dart';
import '../../rules/d20_test.dart';
import '../../rules/outcome.dart';
import 'dice_type.dart';

class DiceRollResult {
  final DiceType diceType;
  final int naturalRoll; // il dado tenuto
  final int modifier;
  final int total;

  /// Tutti i dadi tirati: uno, o due d20 con vantaggio/svantaggio.
  final List<int> dice;
  final RollMode mode;

  /// CD scelta dal DM (null = nessuna).
  final int? dc;

  /// true = CD nascosta: a schermo solo "Successo/Fallimento".
  final bool dcHidden;

  const DiceRollResult({
    required this.diceType,
    required this.naturalRoll,
    required this.modifier,
    required this.total,
    List<int>? dice,
    this.mode = RollMode.normal,
    this.dc,
    this.dcHidden = false,
  }) : dice = dice ?? const [];

  /// Dadi da mostrare (almeno il naturale).
  List<int> get allDice => dice.isEmpty ? [naturalRoll] : dice;

  bool get isCritical {
    return diceType == DiceType.d20 &&
        naturalRoll == 20;
  }
  bool get isCriticalFailure {
    return diceType == DiceType.d20 &&
        naturalRoll == 1;
  }

  /// Esito contro la CD (prova), o null se non c'è CD o il calcolo non riesce:
  /// il tiro resta comunque valido (la partita non si ferma mai).
  OutcomeResult? get outcome {
    final target = dc;
    if (target == null || diceType != DiceType.d20) return null;
    try {
      return resolveOutcome(
        kind: D20TestKind.check,
        natural: naturalRoll,
        total: total,
        target: target,
        targetHidden: dcHidden,
      );
    } catch (_) {
      return null;
    }
  }
}
