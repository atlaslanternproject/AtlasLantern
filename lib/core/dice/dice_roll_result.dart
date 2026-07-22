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
}