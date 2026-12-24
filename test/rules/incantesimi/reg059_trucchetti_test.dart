// REG059 — Trucchetti che crescono: lib/rules/incantesimi/reg059_trucchetti.dart.
// Esempio della regola: livelli 5, 11, 17 del personaggio (SRD 5.2.1 p. 25 e "Cantrip Upgrade").
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG059: 1 volta fino al 4º, 2 dal 5º, 3 dall\'11º, 4 dal 17º', () {
    expect([1, 4, 5, 10, 11, 16, 17, 20].map(cantripScale), [1, 1, 2, 2, 3, 3, 4, 4]);
    expect(cantripUpgradeLevels, [5, 11, 17]);
  });
}
