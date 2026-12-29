// REG116 — Disidratazione (SRD 5.2.1).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('tabella e metà', () {
    expect(waterGallonsPerDay(CreatureSize.tiny), 0.25);
    expect(waterGallonsPerDay(CreatureSize.gargantuan), 64);
    expect(dehydrationExhaustion(CreatureSize.medium, 0.25), isTrue);
    expect(dehydrationExhaustion(CreatureSize.medium, 0.5), isFalse);
  });
}
