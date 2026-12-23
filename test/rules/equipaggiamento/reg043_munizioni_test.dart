// REG043 — Munizioni e recupero: lib/rules/equipaggiamento/reg043_munizioni.dart.
// Esempio della regola: 20 frecce, 7 tiri → 13; recupero 3 dopo 1 minuto → 16.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG043: una munizione per attacco, metà recuperata per difetto', () {
    expect(ammunitionAfter(20, 7), 13);
    expect(ammunitionRecovered(7), 3);
    expect(ammunitionAfter(20, 7) + ammunitionRecovered(7), 16);
    expect(ammunitionRecovered(1), 0);
    expect(ammunitionRecovered(0), 0);
    expect(canFire(0), isFalse);
    expect(canFire(1), isTrue);
    expect(ammunitionAfter(2, 5), 0);
    expect(ammunitionRecoveryMinutes, 1);
  });
}
