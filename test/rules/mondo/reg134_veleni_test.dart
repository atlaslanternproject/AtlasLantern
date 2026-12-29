// REG134 — Veleni (SRD 5.2.1).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('raccolta e ferimento', () {
    expect(harvestPoison(20), HarvestResult.dose);
    expect(harvestPoison(16), HarvestResult.nothing);
    expect(harvestPoison(15), HarvestResult.exposed);
    expect(injuryPoisonDelivered('slashing'), isTrue);
    expect(injuryPoisonDelivered('bludgeoning'), isFalse);
  });
}
