// Elenco dei dadi che si possono scegliere nell'app.
// Dadi: modulo da riordinare nel "Riordino dadi" (qui solo commenti).
import 'dice_type.dart';
/// Elenco ufficiale dei dadi disponibili in AtlasLantern.
/// Tutta l'app deve leggere da qui.
class DicePicker {
  const DicePicker._();
  static const List<DiceType> all = [
    DiceType.d4,
    DiceType.d6,
    DiceType.d8,
    DiceType.d10,
    DiceType.d12,
    DiceType.d20,
    DiceType.d100,
  ];
}