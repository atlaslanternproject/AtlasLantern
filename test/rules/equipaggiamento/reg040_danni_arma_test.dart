// REG040 — Danni di un'arma: lib/rules/equipaggiamento/reg040_danni_arma.dart.
// Esempio della regola: Spada lunga a due mani FOR +3 → 1d10 + 3; attacco extra → +0; FOR −1 → −1.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG040: versatile a due mani e attacco extra senza modificatore positivo', () {
    final two = weaponDamage(dice: '1d8', versatileDice: '1d10', twoHandedMelee: true, abilityMod: 3);
    expect([two.dice, two.modifier.value], ['1d10', 3]);
    final one = weaponDamage(dice: '1d8', versatileDice: '1d10', abilityMod: 3);
    expect(one.dice, '1d8');
    expect(weaponDamage(dice: '1d4', abilityMod: 3, extraAttack: true).modifier.value, 0);
    expect(weaponDamage(dice: '1d4', abilityMod: -1, extraAttack: true).modifier.value, -1);
  });
}
