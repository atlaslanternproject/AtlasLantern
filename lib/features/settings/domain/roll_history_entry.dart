// Una voce dello storico dei tiri (Gameplay, 03/12/2026): il tiro (dado,
// naturale, modificatore, totale), se è stato fatto con un dado fisico e quando.
// Solo dati, salvati sul dispositivo (roll_history_provider.dart).
import '../../../core/dice/dice_roll_result.dart';
import '../../../core/dice/dice_type.dart';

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
    return RollHistoryEntry(
      result: DiceRollResult(
        diceType: dice,
        naturalRoll: natural,
        modifier: modifier,
        total: natural + modifier,
      ),
      physical: raw['physical'] == true,
      at: DateTime.fromMillisecondsSinceEpoch(at),
    );
  }
}
