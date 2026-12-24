// Test del controllo "righe d'intestazione nel testo" (24/12/2026): la tabellina
// "Componente" o le righe "Tempo di lancio / Gittata / Componenti / Durata" finite
// per errore nel testo di un incantesimo vengono segnalate; i 13 testi corretti
// restano approvati e i loro dati stanno nei campi giusti.
// Se fallisce: leggere il problema stampato e togliere la riga dal testo sorgente.
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/compendium/domain/compendium_entry.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_pack.dart';
import 'package:atlaslantern_flutter/compendium/domain/pack_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  CompendiumEntry spell(String id, String it, String en) => CompendiumEntry(
        id: id, slug: 'spell.x${id.toLowerCase()}', type: 'spell', source: EntrySource.srd52, status: EntryStatus.approvata, version: 1,
        name: const {'it': 'Prova', 'en': 'Test'},
        data: const {'level': 1, 'school': 'x', 'classes': [], 'castingTime': 'action', 'range': {}, 'components': ['v'], 'duration': 'x', 'concentration': false, 'ritual': false},
        text: {'it': it, 'en': en},
      );

  test('segnala la tabellina "Componente" e le righe d\'intestazione', () {
    final p = validatePack(
      CompendiumPack(pack: 't', source: EntrySource.srd52, version: 1, attribution: 'CC', entries: [
        spell('SPL001', '| Componente: | V |\n| --- | --- |\n\nTesto.', 'Text.'),
        spell('SPL002', 'Testo.', '**Casting Time:** Action\n\nText.'),
        spell('SPL003', 'Testo con una tabella vera:\n\n| d6 | Effetto |\n| --- | --- |', 'Text.'),
      ]),
      public: true,
    ).join('\n');
    expect(p, contains('SPL001'));
    expect(p, contains('SPL002'));
    expect(p.split('\n').where((l) => l.startsWith('SPL')), hasLength(2), reason: 'le tabelle vere degli incantesimi restano');
  });

  test('i 13 testi corretti restano approvati, con i dati nei campi', () {
    final src = jsonDecode(File('tool/compendium/source/spells.json').readAsStringSync()) as Map;
    final reviews = (jsonDecode(File('tool/compendium/reviews.json').readAsStringSync()) as Map)['reviews'] as Map;
    final byId = {for (final e in src['entries'] as List) (e as Map)['id']: e};
    const fixed = ['CAN011', 'CAN024', 'CAN031', 'CAN034', 'SPL044', 'SPL045', 'SPL052', 'SPL100', 'SPL105', 'SPL122', 'SPL230', 'SPL349', 'SPL350'];
    for (final id in fixed) {
      final e = byId[id] as Map;
      expect((reviews[id] as Map)['status'], 'approvata', reason: id);
      expect((e['data'] as Map)['components'], isNotEmpty, reason: id);
      for (final t in (e['text'] as Map).values) {
        expect(strayHeaders.hasMatch(t as String), isFalse, reason: id);
      }
    }
    final chill = byId['CAN034'] as Map;
    expect((chill['data'] as Map)['castingTime'], 'action');
    expect((chill['data'] as Map)['range'], {'kind': 'touch'});
    expect((chill['data'] as Map)['duration'], 'Instantaneous');
    expect((byId['SPL052'] as Map)['data']['material'], isNotNull);
  });
}
