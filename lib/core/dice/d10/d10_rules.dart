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