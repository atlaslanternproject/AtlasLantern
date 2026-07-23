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