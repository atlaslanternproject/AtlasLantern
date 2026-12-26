// Dati delle classi su tutti i 20 livelli (24/12/2026): ogni classe si legge, nomi IT/EN di
// privilegi e colonne, colonne di 20 valori, sottoclasse al 3°, bonus di competenza (REG003)
// e slot degli incantatori completi uguali alla tabella SRD 5.2.1.
// Se fallisce: dati in tool/compendium/source/classes/ o lib/rules/classi/class_check.dart.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';
import 'classi_helpers.dart';

void main() {
  final entries = classEntries();

  test('ogni classe del pacchetto si legge senza problemi', () {
    expect(entries, isNotEmpty);
    for (final e in entries) {
      expect(classProblems(e.data), isEmpty, reason: e.id);
      expect(ClassData.fromData(e.data), isNotNull, reason: e.id);
    }
  });

  test('privilegi: livelli 1–20, nomi IT ed EN, sottoclasse al 3° livello', () {
    for (final e in entries) {
      final c = ClassData.fromData(e.data)!;
      for (final f in c.features) {
        expect(f.level, inInclusiveRange(1, 20), reason: '${e.id} ${f.code}');
        expect(f.name['it'], isNotEmpty, reason: '${e.id} ${f.code}');
        expect(f.name['en'], isNotEmpty, reason: '${e.id} ${f.code}');
      }
      expect(classFeaturesAt(c, 1), isNotEmpty, reason: e.id);
      expect(classFeaturesAt(c, 3).any((f) => f.code.endsWith('Subclass')), isTrue, reason: e.id);
      expect(classFeaturesAt(c, 19).map((f) => f.code), contains('epicBoon'), reason: e.id);
      expect(classFeaturesUpTo(c, 20).length, c.features.length, reason: e.id);
    }
  });

  test('colonne: 20 valori e nomi IT ed EN', () {
    for (final e in entries) {
      for (final col in ClassData.fromData(e.data)!.columns) {
        expect(col.values, hasLength(20), reason: '${e.id} ${col.code}');
        expect(col.name['it'], isNotEmpty, reason: '${e.id} ${col.code}');
        expect(col.name['en'], isNotEmpty, reason: '${e.id} ${col.code}');
      }
    }
  });

  test('incantatori completi: trucchetti e slot livello per livello come nella tabella SRD', () {
    for (final e in entries) {
      final c = ClassData.fromData(e.data)!;
      if (c.spellcasting?.kind != CasterKind.full) continue;
      var last = 0;
      for (var level = 1; level <= 20; level++) {
        expect(spellSlotsAt(c, level), nine(fullCasterSlots[level - 1]), reason: '${e.id} livello $level');
        expect(preparedSpells(c, level), greaterThanOrEqualTo(last), reason: '${e.id} livello $level');
        last = preparedSpells(c, level);
        expect(cantripsKnown(c, level), greaterThan(0), reason: '${e.id} livello $level');
      }
      expect(highestSpellLevel(c, 20), 9, reason: e.id);
    }
  });

  test('bonus di competenza della tabella = REG003 a ogni livello', () {
    const pb = [2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5, 6, 6, 6, 6];
    for (var level = 1; level <= 20; level++) {
      expect(proficiencyBonus(level), pb[level - 1], reason: 'livello $level');
    }
  });
}
