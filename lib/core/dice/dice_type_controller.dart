import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dice_type.dart';
class DiceTypeController extends Notifier<DiceType> {
  @override
  DiceType build() {
    return DiceType.d20;
  }
  void select(
    DiceType type,
  ) {
    state = type;
  }
}
final selectedDiceProvider =
    NotifierProvider<DiceTypeController, DiceType>(
  DiceTypeController.new,
);