// REG069 — Libro degli incantesimi del Mago: 6 al 1° livello, +2 a ogni livello (SRD 5.2.1 p. 78).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('esempi della regola', () {
    expect(spellbookSpells('wizard', 1), 6);
    expect(spellbookSpells('wizard', 3), 10);
    expect(spellbookSpells('wizard', 20), 44);
    expect(spellbookSpells('cleric', 1), 0);
    expect(spellbookSpells('wizard', 0), 0);
  });
}
