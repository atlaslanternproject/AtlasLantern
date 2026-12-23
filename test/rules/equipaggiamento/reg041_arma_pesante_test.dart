// REG041 — Arma pesante: lib/rules/equipaggiamento/reg041_arma_pesante.dart.
// Esempio della regola: Spadone con Forza 12 → svantaggio; 13 → normale.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG041: Forza (mischia) o Destrezza (distanza) almeno 13', () {
    expect(heavyWeaponDisadvantage(melee: true, strScore: 12, dexScore: 18), isTrue);
    expect(heavyWeaponDisadvantage(melee: true, strScore: 13, dexScore: 8), isFalse);
    expect(heavyWeaponDisadvantage(melee: false, strScore: 18, dexScore: 12), isTrue);
    expect(heavyWeaponDisadvantage(melee: false, strScore: 8, dexScore: 13), isFalse);
  });
}
