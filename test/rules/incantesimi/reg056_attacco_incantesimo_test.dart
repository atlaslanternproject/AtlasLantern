// REG056 — Modificatore di attacco con incantesimo: lib/rules/incantesimi/reg056_attacco_incantesimo.dart.
// Esempio della regola: Carisma +4, competenza +3 → +7 (SRD 5.2.1 p. 106).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG056: mod. della caratteristica + competenza', () {
    expect(spellAttackBonus(abilityMod: 4, proficiency: 3), 7);
    expect(spellAttackBonus(abilityMod: -1, proficiency: 2), 1);
    expect(reg056Info.srdPage, 106);
  });
}
