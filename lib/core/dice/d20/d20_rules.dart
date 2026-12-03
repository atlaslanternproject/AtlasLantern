// Regole del d20: valore minimo 1, massimo 20; critico con 20, fallimento con 1.
// Per ora non usato da nessuna parte.
// Dadi: modulo da riordinare nel "Riordino dadi" (qui solo commenti).
import '../rules/dice_rules.dart';
class D20Rules extends DiceRules {
  const D20Rules();
  @override
  int get maxValue => 20;
  @override
  int get minValue => 1;
  @override
  int get criticalValue => 20;
  @override
  int get failureValue => 1;
}