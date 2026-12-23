// REG046 — Classe Armatura: lib/rules/equipaggiamento/reg046_classe_armatura.dart.
// Esempio della regola: Giaco di maglia, DES +3, scudo addestrato → 17.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG046: senza armatura, leggera, media (max +2), pesante, scudo', () {
    const shirt = ArmorAc(base: 13, addDex: true, dexMax: 2);
    expect(armorClass(dexMod: 3, armor: shirt, shieldBonus: 2).value, 17);
    expect(armorClass(dexMod: 3).value, 13); // senza armatura: 10 + 3
    expect(armorClass(dexMod: 3, armor: const ArmorAc(base: 11, addDex: true)).value, 14);
    expect(armorClass(dexMod: -1, armor: shirt).value, 12); // il tetto vale solo verso l'alto
    expect(armorClass(dexMod: 3, armor: const ArmorAc(base: 18, addDex: false)).value, 18);
    expect(armorClass(dexMod: 0, shieldBonus: 2, shieldTrained: false).value, 10);
  });
}
