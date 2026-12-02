// Regole del d12: valore minimo 1, massimo 12; critico con 12, fallimento con 1.
// Per ora non usato da nessuna parte.
// Dadi: modulo da riordinare nel "Riordino dadi" (qui solo commenti).
import '../rules/dice_rules.dart';
class D12Rules extends DiceRules {
  const D12Rules();
  @override
  int get maxValue => 12;
  @override
  int get minValue => 1;
  @override
  int get criticalValue => 12;
  @override
  int get failureValue => 1;
}