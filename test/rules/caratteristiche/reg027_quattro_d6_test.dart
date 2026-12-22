// REG027 — Tiro casuale: 4d6 tenendo i 3 più alti: lib/rules/caratteristiche/reg027_quattro_d6.dart.
// Esempio della regola: dadi 6, 3, 1, 5 → 6 + 5 + 3 = 14 (si scarta l'1).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG027: Tiro casuale: 4d6 tenendo i 3 più alti', () {
    final e = fourD6DropLowest([6, 3, 1, 5]);
    expect(e.value, 14);
    expect(e.steps.last.detail, '1');
    expect(() => fourD6DropLowest([6, 6, 6]), throwsArgumentError);
    expect(() => fourD6DropLowest([7, 1, 1, 1]), throwsRangeError);
  });
}
