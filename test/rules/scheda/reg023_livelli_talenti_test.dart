// REG023 — Livelli dei talenti di classe: lib/rules/scheda/reg023_livelli_talenti.dart.
// Esempio della regola: livello 9 con 1 talento → promemoria "2 secondo le regole".
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG023: Livelli dei talenti di classe', () {
    final n = checkClassFeats('feats', classLevel: 9, recorded: 1)!;
    expect([n.sheet, n.rules], [1, 2]);
    expect(checkClassFeats('feats', classLevel: 3, recorded: 0), isNull);
  });
}
