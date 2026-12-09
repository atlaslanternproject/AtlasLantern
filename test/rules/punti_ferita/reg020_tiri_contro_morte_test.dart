// REG020 — Tiri salvezza contro la morte: lib/rules/punti_ferita/reg020_tiri_contro_morte.dart.
// Esempio della regola: 1 successo e 1 fallimento, poi 1 naturale → 3 fallimenti: morte.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG020: Tiri salvezza contro la morte', () {
    final r = const DeathSaves(successes: 1, failures: 1).roll(1);
    expect(r.state, DeathState.dead);
    expect(const DeathSaves().roll(20).state, DeathState.revived);
    expect(const DeathSaves().roll(10).saves.successes, 1);
  });
}
