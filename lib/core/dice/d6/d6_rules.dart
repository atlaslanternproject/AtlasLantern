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