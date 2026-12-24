// REG067: trucchetti, incantesimi preparati e slot della classe (24/12/2026), dati veri SRD 5.2.1.
// Se fallisce: lib/rules/classi/reg067_incantesimi_classe.dart o i dati delle classi.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';
import 'classi_helpers.dart';

void main() {
  const prepared = [4, 5, 6, 7, 9, 10, 11, 12, 14, 15, 16, 16, 17, 17, 18, 18, 19, 20, 21, 22];

  test('Bardo, Chierico e Druido: incantesimi preparati in tutti i 20 livelli', () {
    for (final id in ['CLS002', 'CLS003', 'CLS004']) {
      expect([for (var l = 1; l <= 20; l++) preparedSpells(klass(id), l)], prepared, reason: id);
    }
  });

  test('trucchetti: Bardo e Druido 2→3→4, Chierico 3→4→5', () {
    List<int> row(String id) => [for (var l = 1; l <= 20; l++) cantripsKnown(klass(id), l)];
    final twoToFour = [...List.filled(3, 2), ...List.filled(6, 3), ...List.filled(11, 4)];
    expect(row('CLS002'), twoToFour);
    expect(row('CLS004'), twoToFour);
    expect(row('CLS003'), [...List.filled(3, 3), ...List.filled(6, 4), ...List.filled(11, 5)]);
  });

  test('Mago: 3→4→5 trucchetti e incantesimi preparati in tutti i 20 livelli', () {
    final c = klass('CLS007');
    expect([for (var l = 1; l <= 20; l++) preparedSpells(c, l)], [4, 5, 6, 7, 9, 10, 11, 12, 14, 15, 16, 16, 17, 18, 19, 21, 22, 23, 24, 25]);
    expect([for (var l = 1; l <= 20; l++) cantripsKnown(c, l)], [...List.filled(3, 3), ...List.filled(6, 4), ...List.filled(11, 5)]);
    expect(spellSlotsAt(c, 5).take(3), [4, 3, 2]);
  });

  test('Paladino e Ranger: incantatori a metà, slot e preparati in tutti i 20 livelli', () {
    const half = [
      [2], [2], [3], [3], [4, 2], [4, 2], [4, 3], [4, 3], [4, 3, 2], [4, 3, 2], [4, 3, 3], [4, 3, 3], //
      [4, 3, 3, 1], [4, 3, 3, 1], [4, 3, 3, 2], [4, 3, 3, 2], [4, 3, 3, 3, 1], [4, 3, 3, 3, 1], [4, 3, 3, 3, 2], [4, 3, 3, 3, 2],
    ];
    const prepared = [2, 3, 4, 5, 6, 6, 7, 7, 9, 9, 10, 10, 11, 11, 12, 12, 14, 14, 15, 15];
    for (final id in ['CLS009', 'CLS010']) {
      final c = klass(id);
      for (var l = 1; l <= 20; l++) {
        expect(spellSlotsAt(c, l), nine(half[l - 1]), reason: '$id livello $l');
        expect(preparedSpells(c, l), prepared[l - 1], reason: '$id livello $l');
        expect(cantripsKnown(c, l), 0, reason: id);
      }
      expect(highestSpellLevel(c, 20), 5, reason: id);
    }
  });

  test('Stregone: trucchetti 4→5→6 e preparati in tutti i 20 livelli', () {
    final c = klass('CLS011');
    expect([for (var l = 1; l <= 20; l++) preparedSpells(c, l)], [2, 4, 6, 7, 9, 10, 11, 12, 14, 15, 16, 16, 17, 17, 18, 18, 19, 20, 21, 22]);
    expect([for (var l = 1; l <= 20; l++) cantripsKnown(c, l)], [...List.filled(3, 4), ...List.filled(6, 5), ...List.filled(11, 6)]);
  });

  test('Warlock: Magia del patto, slot e livello degli slot in tutti i 20 livelli', () {
    final c = klass('CLS012');
    const slots = [1, 2, 2, 2, 2, 2, 2, 2, 2, 2, 3, 3, 3, 3, 3, 3, 4, 4, 4, 4];
    const level = [1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5];
    for (var l = 1; l <= 20; l++) {
      expect(pactSlotLevel(c, l), level[l - 1], reason: 'livello $l');
      final row = spellSlotsAt(c, l);
      expect(row[level[l - 1] - 1], slots[l - 1], reason: 'livello $l');
      expect(row.fold(0, (a, b) => a + b), slots[l - 1], reason: 'livello $l');
    }
    expect([for (var l = 1; l <= 20; l++) preparedSpells(c, l)], [2, 3, 4, 5, 6, 7, 8, 9, 10, 10, 11, 11, 12, 12, 13, 13, 14, 14, 15, 15]);
    expect([for (var l = 1; l <= 20; l++) cantripsKnown(c, l)], [...List.filled(3, 2), ...List.filled(6, 3), ...List.filled(11, 4)]);
    expect(highestSpellLevel(c, 20), 5);
  });

  test('Guerriero, Ladro e Monaco: niente incantesimi', () {
    for (final id in ['CLS005', 'CLS006', 'CLS008']) {
      expect(klass(id).spellcasting, isNull, reason: id);
      expect(highestSpellLevel(klass(id), 20), 0, reason: id);
    }
  });

  test('Barbaro: niente incantesimi, livelli fuori da 1–20 rifiutati', () {
    final c = klass('CLS001');
    expect(c.spellcasting, isNull);
    expect(spellSlotsAt(c, 20), List.filled(9, 0));
    expect(cantripsKnown(c, 20), 0);
    expect(highestSpellLevel(c, 20), 0);
    expect(() => spellSlotsAt(c, 0), throwsRangeError);
  });

  test('Bardo di 5° livello: slot 4/3/2, incantesimi fino al 3° livello', () {
    final c = klass('CLS002');
    expect(spellSlotsAt(c, 5).take(3), [4, 3, 2]);
    expect(highestSpellLevel(c, 5), 3);
    expect(pactSlotLevel(c, 5), 0);
  });
}
