// Una voce dello storico dei tiri (Gameplay, 03/12/2026): il tiro (dado,
// naturale, modificatore, totale), se è stato fatto con un dado fisico e quando.
// Solo dati, salvati sul dispositivo (roll_history_provider.dart).
// Motore di base (08/12/2026): anche i due d20, la modalità e la CD; le voci
// vecchie senza questi campi si leggono come prima.
import '../../../core/dice/dice_roll_result.dart';
import '../../../core/dice/dice_service.dart';
import '../../../core/dice/dice_type.dart';
import '../../../rules/advantage.dart';

class RollHistoryEntry {
  const RollHistoryEntry({
    required this.result,
    required this.physical,
    required this.at,
  });

  final DiceRollResult result;

  /// true = numero scritto dal giocatore (dado fisico).
  final bool physical;
  final DateTime at;

  Map<String, Object> toMap() => {
        'dice': result.diceType.name,
        'natural': result.naturalRoll,
        'modifier': result.modifier,
        'physical': physical,
        if (result.dice.length > 1) 'dice2': result.dice,
        if (result.mode != RollMode.normal) 'mode': result.mode.name,
        if (result.dc != null) 'dc': result.dc!,
        if (result.dcHidden) 'dcHidden': true,
        'at': at.millisecondsSinceEpoch,
      };

  /// null se la voce salvata non è valida (si scarta senza errori).
  static RollHistoryEntry? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final dice = DiceType.values.where((d) => d.name == raw['dice']).firstOrNull;
    final natural = raw['natural'];
    final modifier = raw['modifier'];
    final at = raw['at'];
    if (dice == null || natural is! int || modifier is! int || at is! int) return null;
    if (natural < 1 || natural > dice.sides) return null;
    final mode = RollMode.values.where((m) => m.name == raw['mode']).firstOrNull ?? RollMode.normal;
    final pair = raw['dice2'];
    final values = pair is List && pair.length == 2 && pair.every((v) => v is int && v >= 1 && v <= dice.sides)
        ? pair.cast<int>()
        : [natural];
    final dc = raw['dc'];
    return RollHistoryEntry(
      result: DiceService.fromDice(dice, values,
          modifier: modifier,
          mode: values.length == 2 ? mode : RollMode.normal,
          dc: dc is int ? dc : null,
          dcHidden: raw['dcHidden'] == true),
      physical: raw['physical'] == true,
      at: DateTime.fromMillisecondsSinceEpoch(at),
    );
  }
}
