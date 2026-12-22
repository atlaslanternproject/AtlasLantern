// REG035 — Sintonia (massimo 3 oggetti): lib/rules/oggetti/reg035_sintonia.dart.
// Esempio della regola: 4 oggetti in sintonia → avviso (4 su 3).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG035: Sintonia (massimo 3 oggetti)', () {
    expect(maxAttunedItems, 3);
    expect(checkAttunement(3), isNull);
    final n = checkAttunement(4)!;
    expect([n.code, n.sheet, n.rules], ['attunement_over', 4, 3]);
  });
}
