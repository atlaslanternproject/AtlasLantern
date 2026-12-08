// Tiro casuale di un dado con modificatore (regola, nessuna interfaccia).
// Numero di facce da dice_type.dart (unico punto). Vantaggio/svantaggio e dado
// tenuto dal Motore di base (lib/rules/advantage.dart): due d20, solo per il d20.
// [random] fissabile nei test.
import 'dart:math';
import '../../rules/advantage.dart';
import 'dice_roll_result.dart';
import 'dice_type.dart';

class DiceService {
  DiceService({Random? random}) : _random = random ?? Random();

  final Random _random;

  DiceRollResult roll(
    DiceType diceType, {
    int modifier = 0,
    RollMode mode = RollMode.normal,
    int? dc,
    bool dcHidden = false,
  }) {
    final effective = diceType == DiceType.d20 ? mode : RollMode.normal;
    final dice = [
      for (var i = 0; i < d20Count(effective); i++) _random.nextInt(diceType.sides) + 1,
    ];
    return fromDice(diceType, dice,
        modifier: modifier, mode: effective, dc: dc, dcHidden: dcHidden);
  }

  /// Risultato da dadi già tirati (anche dadi fisici scritti dal giocatore).
  static DiceRollResult fromDice(
    DiceType diceType,
    List<int> dice, {
    int modifier = 0,
    RollMode mode = RollMode.normal,
    int? dc,
    bool dcHidden = false,
  }) {
    final natural = keptD20(mode, dice);
    return DiceRollResult(
      diceType: diceType,
      naturalRoll: natural,
      modifier: modifier,
      total: natural + modifier,
      dice: List.unmodifiable(dice),
      mode: mode,
      dc: diceType == DiceType.d20 ? dc : null,
      dcHidden: dcHidden,
    );
  }
}
