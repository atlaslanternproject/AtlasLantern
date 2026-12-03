// Tiro casuale di un dado con modificatore (regola, nessuna interfaccia).
// Numero di facce da dice_type.dart (unico punto).
import 'dart:math';
import 'dice_roll_result.dart';
import 'dice_type.dart';

class DiceService {
  final Random _random = Random();

  DiceRollResult roll(DiceType diceType, {int modifier = 0}) {
    final naturalRoll = _random.nextInt(diceType.sides) + 1;
    return DiceRollResult(
      diceType: diceType,
      naturalRoll: naturalRoll,
      modifier: modifier,
      total: naturalRoll + modifier,
    );
  }
}
