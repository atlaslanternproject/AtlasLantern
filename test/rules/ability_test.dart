// Test del Motore di base: caratteristiche (lib/rules/ability.dart).
import 'package:atlaslantern_flutter/rules/ability.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('modificatore per tutti i punteggi 1–30', () {
    const expected = {1: -5, 2: -4, 3: -4, 8: -1, 9: -1, 10: 0, 11: 0, 12: 1, 15: 2, 20: 5, 29: 9, 30: 10};
    expected.forEach((score, mod) => expect(abilityModifier(score), mod, reason: 'punteggio $score'));
    for (var s = 1; s <= 30; s++) {
      expect(abilityModifier(s), ((s - 10) / 2).floor());
    }
    expect(() => abilityModifier(0), throwsRangeError);
    expect(() => abilityModifier(31), throwsRangeError);
  });

  test('bonus di competenza per tutti i livelli 1–20', () {
    for (var l = 1; l <= 20; l++) {
      final expected = l <= 4 ? 2 : l <= 8 ? 3 : l <= 12 ? 4 : l <= 16 ? 5 : 6;
      expect(proficiencyBonus(l), expected, reason: 'livello $l');
    }
    expect(() => proficiencyBonus(0), throwsRangeError);
    expect(() => proficiencyBonus(21), throwsRangeError);
  });

  test('CD dei tiri salvezza e bonus di attacco con incantesimi', () {
    expect(saveDc(abilityMod: 3, proficiency: 2), 13);
    expect(spellAttackBonus(abilityMod: 3, proficiency: 2), 5);
  });
}
