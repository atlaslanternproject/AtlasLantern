// Specie (24/12/2026): le 9 specie dell'SRD 5.2.1 sono tutte nel pacchetto, con testo IT ed EN,
// icona SPC già disegnata, dati validi, collegamenti alle voci che esistono (senza copie),
// nomi dei tratti e delle opzioni tradotti, approvate il 24/12/2026, mai collegate ai personaggi.
// Se fallisce: tool/compendium/source/species/ o lib/rules/specie/species_data.dart.
import 'dart:io';
import 'package:atlaslantern_flutter/compendium/domain/compendium_entry.dart';
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';
import '../fondamenta_helpers.dart';

void main() {
  final all = packEntries('species_srd.json', speciesType);

  test('le 9 specie dell\'SRD 5.2.1 (pp. 84-86), stesso numero del manuale', () {
    expect(all.map((e) => e.name['en']).toList(),
        ['Dragonborn', 'Elf', 'Gnome', 'Goliath', 'Halfling', 'Dwarf', 'Orc', 'Tiefling', 'Human']);
    expect(all.map((e) => e.id), ['SPC002', 'SPC003', 'SPC004', 'SPC005', 'SPC006', 'SPC007', 'SPC008', 'SPC009', 'SPC010']);
  });

  test('ogni specie: testo IT ed EN, icona SPC, approvata, dati validi', () {
    for (final e in all) {
      expect(e.text['it'], contains('**Tipo di creatura:** umanoide'), reason: e.id);
      expect(e.text['en'], contains('**Creature Type:** Humanoid'), reason: e.id);
      expect(File('assets/models/items/${e.id}.png').existsSync(), isTrue, reason: e.id);
      expect(e.status, EntryStatus.approvata, reason: '${e.id}: approvata il 24/12/2026');
      expect(speciesProblems(e.data), isEmpty, reason: e.id);
      // 29/12/2026 (Parte 7): le voci citate nei dati, più i nomi trovati nel testo.
      expect(e.links.toSet(), containsAll(speciesLinkedIds(e.data)), reason: '${e.id}: collegamenti ⊇ voci citate');
    }
  });

  test('collegamenti alle voci che esistono già: incantesimi, condizioni, danni, abilità, talenti, regole', () {
    final known = {
      ...packIds('spells_srd.json'), ...packIds('conditions_srd.json'), ...packIds('rules_srd.json'), ...packIds('feats_srd.json'),
    };
    for (final e in all) {
      for (final id in e.links) {
        expect(known, contains(id), reason: '${e.id} → $id');
      }
    }
  });

  test('nomi di tratti e opzioni tradotti in IT ed EN (nessun codice a vista)', () async {
    for (final lang in ['it', 'en']) {
      final l = await l10nFor(lang);
      for (final e in all) {
        final s = SpeciesData.fromData(e.data)!;
        for (final t in s.traits) {
          expect(l.speciesTraitName(t.code), isNot(t.code), reason: '$lang ${t.code}');
        }
        for (final o in s.options) {
          expect(l.speciesOptionName(o.code), isNot(o.code), reason: '$lang ${o.code}');
        }
      }
    }
  });

  test('dati sbagliati: ogni problema detto', () {
    Map<String, Object?> ok() => {
          'creatureType': 'humanoid',
          'sizes': ['medium'],
          'speed': 30,
          'traits': [
            {'code': 'luck'},
          ],
        };
    expect(speciesProblems(ok()), isEmpty);
    expect(speciesProblems({...ok(), 'sizes': ['enorme']}), contains('sizes non valido'));
    expect(speciesProblems({...ok(), 'traits': []}), contains('traits mancante'));
    expect(speciesProblems({...ok(), 'traits': [{'code': 'luck', 'uses': 'pb'}]}), contains('tratto luck: uses e recharge vanno insieme'));
    expect(speciesProblems({...ok(), 'traits': [{'code': 'luck', 'spells': {'1': ['OBJ001']}}]}), contains('tratto luck: spells "1" non valido'));
    expect(speciesProblems({...ok(), 'choice': {'trait': 'trance', 'options': []}}), contains('choice.trait non è un tratto della specie'));
  });

  // Dal 26/12/2026 (schema 2) la specie è nel personaggio come CODICE (character_build*.dart);
  // nessuna schermata la usa ancora (arriva con la creazione guidata).
  // Le schermate delle specie sono arrivate con la creazione guidata (29/12/2026, lib/features/creation/).
  // Dal 31/12/2026 anche lo stato di gioco (characters/domain/state: gli usi dei tratti).
  // Dal 30/12/2026 le leggono anche la SCHEDA e Sali di livello (characters/domain/sheet, numbers e level_up, presentation/sheet e la riga sotto il nome).
  test('le specie sono nel personaggio solo come dati, fuori dalla creazione guidata e dalla scheda', () {
    final hits = Directory('lib/features').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))
        .where((f) => !['features/creation/', 'characters/domain/sheet/', 'characters/domain/numbers/', 'characters/domain/level_up/', 'characters/domain/state/', 'characters/presentation/sheet/', 'character_labels.dart'].any(f.uri.path.contains)).where(
          (f) => f.readAsStringSync().contains('species'),
        );
    expect(hits.map((f) => f.uri.pathSegments.last).toSet(), {'character_build.dart', 'character_build_codec.dart', 'character_build_check.dart'});
  });
}
