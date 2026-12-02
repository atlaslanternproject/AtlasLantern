// Tiro casuale di un dado con modificatore (regola, nessuna interfaccia).
// Dadi: modulo da riordinare nel "Riordino dadi" (qui solo commenti).
import 'dart:math';
import 'dice_roll_result.dart';
import 'dice_type.dart';
class DiceService {
  final Random _random = Random();
  DiceRollResult roll(
    DiceType diceType, {
    int modifier = 0,
  }) {
    final maxValue = switch (diceType) {
      DiceType.d3 => 3,
      DiceType.d4 => 4,
      DiceType.d6 => 6,
      DiceType.d8 => 8,
      DiceType.d10 => 10,
      DiceType.d12 => 12,
      DiceType.d20 => 20,
      DiceType.d100 => 100,
    };
    final naturalRoll =
        _random.nextInt(maxValue) + 1;
    return DiceRollResult(
      diceType: diceType,
      naturalRoll: naturalRoll,
      modifier: modifier,
      total: naturalRoll + modifier,
    );
  }
}