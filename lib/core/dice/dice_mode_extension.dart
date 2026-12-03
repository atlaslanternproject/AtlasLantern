// Nome e descrizione dei modi di tiro.
// Nota: testi scritti qui e non nei file di traduzione (le impostazioni usano già l10n).
// Dadi: modulo da riordinare nel "Riordino dadi" (qui solo commenti).
import 'dice_mode.dart';
extension DiceModeExtension on DiceMode {
  String get label {
    switch(this){
      case DiceMode.automatic:
        return 'Automatico';
      case DiceMode.manual:
        return 'Manuale';
    }
  }
  String get description {
    switch(this){
      case DiceMode.automatic:
        return 'Tiro automatico';
      case DiceMode.manual:
        return 'Inserimento manuale';
    }
  }
}