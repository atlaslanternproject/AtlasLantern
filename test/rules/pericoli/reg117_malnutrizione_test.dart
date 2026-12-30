// REG117 — Malnutrizione (SRD 5.2.1).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('tiro salvezza e digiuno', () {
    expect(foodPoundsPerDay(CreatureSize.large), 4);
    expect(malnutritionNeedsSave(CreatureSize.medium, 0.25), isTrue);
    expect(malnutritionNeedsSave(CreatureSize.medium, 0), isFalse);
    expect(starvationExhaustion(4), 0);
    expect(starvationExhaustion(7), 3);
  });
}
