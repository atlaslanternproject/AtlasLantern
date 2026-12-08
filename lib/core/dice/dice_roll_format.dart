// Dettaglio di un tiro sempre visibile (Gameplay, 03/12/2026): "14 + 5 = 19",
// "14 − 2 = 12", oppure solo "14" senza modificatore. Solo cifre e segni: uguale
// in tutte le lingue. Lo usano il risultato del tiro e lo storico.
// Con vantaggio/svantaggio (08/12/2026) prima i due dadi: "[14, 7] → 14 + 5 = 19".
import 'dice_roll_result.dart';

extension DiceRollDetail on DiceRollResult {
  String get detail {
    final pair = allDice.length > 1 ? '[${allDice.join(', ')}] → ' : '';
    if (modifier == 0) return '$pair$naturalRoll';
    final sign = modifier > 0 ? '+' : '−'; // segno meno tipografico
    return '$pair$naturalRoll $sign ${modifier.abs()} = $total';
  }
}

/// Percorso del modello 3D del dado, o null se il dado non ne ha uno (d3, d100).
String? diceModelAsset(String diceName) => const {
      'd4', 'd6', 'd8', 'd10', 'd12', 'd20',
    }.contains(diceName)
        ? 'assets/models/dice/$diceName.glb'
        : null;
