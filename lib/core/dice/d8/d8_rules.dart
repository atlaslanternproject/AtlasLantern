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