// Dado scelto (diceTypeProvider), partenza d20.
// Dadi: modulo da riordinare nel "Riordino dadi" (qui solo commenti).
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
final diceTypeProvider =
    NotifierProvider<DiceTypeController, DiceType>(
  DiceTypeController.new,
);