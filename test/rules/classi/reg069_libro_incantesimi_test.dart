// REG069 — Libro degli incantesimi: 6 al 1° livello, +2 a ogni livello (SRD 5.2.1 p. 78). Che la
// classe lo abbia lo dicono i dati (spellcasting.spellbook), non il suo nome.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';
import 'classi_helpers.dart';

void main() {
  test('esempi della regola', () {
    final wizard = klass('CLS007');
    expect([0, 1, 3, 20].map((l) => spellbookSpells(wizard, l)), [0, 6, 10, 44]);
    for (final e in classEntries().where((e) => e.id != 'CLS007')) {
      expect(spellbookSpells(ClassData.fromData(e.data)!, 1), 0, reason: e.id);
    }
  });

  test('una classe qualunque con spellbook nei dati ha il libro', () {
    final d = Map<String, Object?>.from(classEntries().firstWhere((e) => e.id == 'CLS011').data);
    d['spellcasting'] = {...d['spellcasting']! as Map, 'spellbook': {'start': 4, 'perLevel': 1}};
    expect(spellbookSpells(ClassData.fromData(d)!, 3), 6);
  });
}
