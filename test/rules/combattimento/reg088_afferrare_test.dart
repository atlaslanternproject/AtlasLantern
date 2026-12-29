// REG088 — Afferrare e sfuggire (SRD 5.2.1 p. 182).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('esempi', () {
    expect(escapesGrapple(14, 13), isTrue);
    expect(escapesGrapple(12, 13), isFalse);
    expect(dragMovementCost(10, grappler: CreatureSize.medium, target: CreatureSize.medium), 20);
    expect(dragMovementCost(10, grappler: CreatureSize.medium, target: CreatureSize.tiny), 10);
    expect(dragMovementCost(10, grappler: CreatureSize.huge, target: CreatureSize.medium), 10);
  });
}
