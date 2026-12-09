// REG011 — Bonus di attacco con un'arma: lib/rules/tiri/reg011_bonus_attacco_arma.dart.
// Esempio della regola: Destrezza +2, competente, livello 1 → +4.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG011: Bonus di attacco con un\'arma', () {
    expect(weaponAttackBonus(abilityMod: 2, proficient: true, proficiency: 2).value, 4);
    expect(weaponAttackBonus(abilityMod: 2, proficient: false, proficiency: 2).value, 2);
  });
}
