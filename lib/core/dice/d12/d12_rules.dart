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