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