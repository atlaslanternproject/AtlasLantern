// Regole del d8: valore minimo 1, massimo 8; critico con 8, fallimento con 1.
// Per ora non usato da nessuna parte.
// Dadi: modulo da riordinare nel "Riordino dadi" (qui solo commenti).
import '../rules/dice_rules.dart';
class D8Rules extends DiceRules {
  const D8Rules();
  @override
  int get maxValue => 8;
  @override
  int get minValue => 1;
  @override
  int get criticalValue => 8;
  @override
  int get failureValue => 1;
}