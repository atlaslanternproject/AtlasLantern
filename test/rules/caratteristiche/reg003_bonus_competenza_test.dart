// REG003 — Bonus di competenza: lib/rules/caratteristiche/reg003_bonus_competenza.dart.
// Esempio della regola: livello 1 → +2 · 5 → +3 · 17 → +6.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG003: Bonus di competenza', () {
    expect([1, 4, 5, 9, 13, 17, 20].map(proficiencyBonus), [2, 2, 3, 4, 5, 6, 6]);
    expect(() => proficiencyBonus(21), throwsRangeError);
  });
}
