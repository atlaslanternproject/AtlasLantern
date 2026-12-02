// Regole del d4: valore minimo 1, massimo 4; critico con 4, fallimento con 1.
// Per ora non usato da nessuna parte.
// Dadi: modulo da riordinare nel "Riordino dadi" (qui solo commenti).
import '../rules/dice_rules.dart';
class D4Rules extends DiceRules {
  const D4Rules();
  @override
  int get maxValue => 4;
  @override
  int get minValue => 1;
  @override
  int get criticalValue => 4;
  @override
  int get failureValue => 1;
}