// REG034 — Consumabili: lib/rules/oggetti/reg034_consumabili.dart.
// Esempio della regola: 20 frecce, un colpo → 19; Annulla → 20.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG034: Consumabili', () {
    const arrows = Consumable(20);
    expect(arrows.use().quantity, 19);
    expect(const Consumable(1).use().isEmpty, isTrue);
    expect(() => const Consumable(0).use(), throwsStateError);
  });
}
