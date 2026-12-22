// REG015 — Velocità con le condizioni: lib/rules/condizioni/reg015_velocita_condizioni.dart.
// Esempio della regola: 9 m (30 piedi) con Indebolimento 2 → 6 m (20 piedi).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG015: Velocità con le condizioni', () {
    expect(speedWithConditions(30, const {}, exhaustionLevel: 2), 20);
    expect(speedWithConditions(30, {'speed.zero'}), 0);
    expect(speedWithConditions(10, const {}, exhaustionLevel: 5), 0);
  });
}
