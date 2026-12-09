// REG031 — Carico (capacità di trasporto): lib/rules/carico/reg031_carico.dart.
// Esempio della regola: Forza 10, Media → 150 libbre (75 kg); 160 libbre → avviso.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG031: Carico (capacità di trasporto)', () {
    expect(carryCapacityLb(10), 150);
    expect(carryCapacityLb(10, size: CreatureSize.large), 300);
    expect(carryCapacityLb(10, size: CreatureSize.tiny), 75);
    expect(dragLiftPushLb(10), 300);
    expect(checkLoad(160, strength: 10)?.code, 'overloaded');
    expect(checkLoad(150, strength: 10), isNull);
  });
}
