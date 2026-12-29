// REG144 — Cavalcature, bardature e navi (SRD 5.2.1).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('tiro dei veicoli', () {
    expect(pullCapacityLb([540]), 2700);
    expect(pullCapacityLb([540, 540]), 5400);
    expect(pullCapacityLb([]), 0);
  });
  test('bardatura', () {
    expect(bardingFrom(150000, 65), (600000, 130));
  });
  test('riparare una nave', () {
    expect(shipRepair(10), (10, 20000));
    expect(shipRepair(10, shipyard: true), (5, 10000));
    expect(shipRepair(3, shipyard: true), (2, 3000));
  });
  test('alloggi privati', () {
    expect(privateCabinPassengers(20), 4);
    expect(privateCabinPassengers(3), 0);
  });
}
