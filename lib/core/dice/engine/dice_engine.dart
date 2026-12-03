// Motore del tiro: rotolamento, fermo, attesa di suspense, risultato.
// Per ora non usato da nessuna parte.
// Dadi: modulo da riordinare nel "Riordino dadi" (qui solo commenti).
import 'dart:async';
import '../dice_roll_result.dart';
import '../rules/dice_rules.dart';
import 'dice_state.dart';
class DiceEngine {
  DiceEngine({
    this.suspenseDuration = const Duration(milliseconds: 900),
  });
  final Duration suspenseDuration;
  DiceState state = DiceState.idle;
  DiceRollResult? result;
  Future<DiceState> startRoll(
    DiceRollResult roll,
    DiceRules rules,
  ) async {
    result = roll;
    state = DiceState.rolling;
    return state;
  }
  Future<DiceState> finishRoll(
    DiceRules rules,
  ) async {
    state = DiceState.stopped;
    await Future.delayed(
      const Duration(milliseconds: 250),
    );
    state = DiceState.suspense;
    await Future.delayed(
      suspenseDuration,
    );
    final value = result!.naturalRoll;
    if (value == rules.failureValue) {
      state = DiceState.failure;
    } else if (value == rules.criticalValue) {
      state = DiceState.critical;
    } else {
      state = DiceState.normal;
    }
    await Future.delayed(
      const Duration(milliseconds: 200),
    );
    state = DiceState.waitingTap;
    return state;
  }
  void reset() {
    result = null;
    state = DiceState.idle;
  }
}