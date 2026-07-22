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