// REG001 — Limiti del punteggio di caratteristica: lib/rules/caratteristiche/reg001_limiti_punteggio.dart.
// Esempio della regola: 10 è valido; 0 e 31 no.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG001: Limiti del punteggio di caratteristica', () {
    expect(isValidAbilityScore(10), isTrue);
    expect(isValidAbilityScore(0), isFalse);
    expect(isValidAbilityScore(31), isFalse);
    expect([minAbilityScore, maxAbilityScore], [1, 30]);
  });
}
