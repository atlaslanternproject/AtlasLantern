// REG044 — Ricarica: lib/rules/equipaggiamento/reg044_ricarica.dart.
// Esempio della regola: due attacchi con una Balestra leggera → un solo tiro.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG044: una sola munizione per azione con la ricarica', () {
    expect(shotsPerAction(attacks: 2, loading: true), 1);
    expect(shotsPerAction(attacks: 2, loading: false), 2);
    expect(shotsPerAction(attacks: 0, loading: true), 0);
  });
}
