// REG004 — Vantaggio e svantaggio: lib/rules/tiri/reg004_vantaggio_svantaggio.dart.
// Esempio della regola: 3 fonti di vantaggio + 1 di svantaggio → tiro normale.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG004: Vantaggio e svantaggio', () {
    expect(resolveRollMode(advantageSources: 3, disadvantageSources: 1), RollMode.normal);
    expect(resolveRollMode(advantageSources: 2, disadvantageSources: 0), RollMode.advantage);
    expect(d20Count(RollMode.disadvantage), 2);
  });
}
