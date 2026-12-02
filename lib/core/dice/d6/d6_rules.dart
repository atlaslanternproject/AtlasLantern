// Regole del d6: valore minimo 1, massimo 6; critico con 6, fallimento con 1.
// Per ora non usato da nessuna parte.
// Dadi: modulo da riordinare nel "Riordino dadi" (qui solo commenti).
import '../rules/dice_rules.dart';
class D6Rules extends DiceRules {
  const D6Rules();
  @override
  int get maxValue => 6;
  @override
  int get minValue => 1;
  @override
  int get criticalValue => 6;
  @override
  int get failureValue => 1;
}