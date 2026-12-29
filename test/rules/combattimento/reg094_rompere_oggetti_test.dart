// REG094 — Rompere gli oggetti e soglia di danno (SRD 5.2.1 pp. 177, 180).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('tabelle ed esempio della soglia', () {
    expect(objectAc(ObjectMaterial.wood), 15);
    expect(objectAc(ObjectMaterial.adamantine), 23);
    expect(objectHitPoints(CreatureSize.medium, resilient: true), (18, '4d8'));
    expect(objectHitPoints(CreatureSize.tiny, resilient: false), (2, '1d4'));
    expect(objectHitPoints(CreatureSize.huge, resilient: false), isNull);
    expect(damageAfterThreshold(9, 10), 0);
    expect(damageAfterThreshold(11, 10), 11);
  });
}
