// Regole del d10: valore minimo 1, massimo 10; critico con 10, fallimento con 1.
// Per ora non usato da nessuna parte.
// Dadi: modulo da riordinare nel "Riordino dadi" (qui solo commenti).
import '../rules/dice_rules.dart';
class D10Rules extends DiceRules {
  const D10Rules();
  @override
  int get maxValue => 10;
  @override
  int get minValue => 1;
  @override
  int get criticalValue => 10;
  @override
  int get failureValue => 1;
}