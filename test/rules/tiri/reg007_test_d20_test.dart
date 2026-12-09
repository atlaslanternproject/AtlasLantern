// REG007 — Test d20 (prova, tiro salvezza, attacco): lib/rules/tiri/reg007_test_d20.dart.
// Esempio della regola: d20 14, mod. +3, competenza +2 → 19.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG007: Test d20 (prova, tiro salvezza, attacco)', () {
    final r = resolveD20Test(const D20TestInput(kind: D20TestKind.check, abilityMod: 3, proficiency: 2), [14]);
    expect(r.total.value, 19);
    expect(resolveD20Test(const D20TestInput(kind: D20TestKind.save, exhaustionLevel: 2), [10]).total.value, 6);
  });
}
