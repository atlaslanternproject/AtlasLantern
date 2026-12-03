// Risultato di un tiro: dado, numero naturale, modificatore, totale; critico e fallimento.
// Dadi: modulo da riordinare nel "Riordino dadi" (qui solo commenti).
import 'dice_type.dart';
class DiceRollResult {
  final DiceType diceType;
  final int naturalRoll;
  final int modifier;
  final int total;
  const DiceRollResult({
    required this.diceType,
    required this.naturalRoll,
    required this.modifier,
    required this.total,
  });
  bool get isCritical {
    return diceType == DiceType.d20 &&
        naturalRoll == 20;
  }
  bool get isCriticalFailure {
    return diceType == DiceType.d20 &&
        naturalRoll == 1;
  }
}