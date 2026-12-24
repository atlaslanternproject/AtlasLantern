// REG058 — Concentrazione dopo i danni: lib/rules/incantesimi/reg058_concentrazione.dart.
// Esempio della regola: 25 danni → CD 12; minimo 10; massimo 30 (SRD 5.2.1 p. 179).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG058: 10 o metà dei danni per difetto, il più alto', () {
    expect(concentrationDc(0), 10);
    expect(concentrationDc(21), 10);
    expect(concentrationDc(22), 11);
    expect(concentrationDc(25), 12);
  });

  test('REG058: CD massima 30', () {
    expect(maxConcentrationDc, 30);
    expect(concentrationDc(60), 30);
    expect(concentrationDc(61), 30);
    expect(concentrationDc(100), 30);
    expect(concentrationDc(58), 29);
  });
}
