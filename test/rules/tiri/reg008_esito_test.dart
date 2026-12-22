// REG008 — Esito: successo, fallimento, 20 e 1 naturali: lib/rules/tiri/reg008_esito.dart.
// Esempio della regola: prova 15 contro CD 15 → successo · attacco con 20 naturale contro CA 30 → colpo critico.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG008: Esito: successo, fallimento, 20 e 1 naturali', () {
    expect(resolveOutcome(kind: D20TestKind.check, natural: 10, total: 15, target: 15).outcome, Outcome.success);
    expect(resolveOutcome(kind: D20TestKind.attack, natural: 20, total: 21, target: 30).outcome, Outcome.criticalHit);
    expect(resolveOutcome(kind: D20TestKind.check, natural: 20, total: 22, target: 25).isSuccess, isFalse);
  });
}
