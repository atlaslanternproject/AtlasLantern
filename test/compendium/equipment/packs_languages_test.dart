// Dotazioni e lingue SRD 5.2.1 (24/12/2026): conteggi con le tabelle SRD, contenuto collegato
// agli oggetti, peso = somma del contenuto (tabella EN), d12 delle lingue standard, voci da
// approvare (solo Revisione, mai agli ospiti) e righe della scheda.
// Se fallisce: tool/compendium/source/objects/obj029-035_*, source/languages/ e
// dart run tool/build_compendium.dart.
import 'package:atlaslantern_flutter/compendium/domain/compendium_category.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_entry.dart';
import 'package:atlaslantern_flutter/compendium/domain/item_price.dart';
import 'package:atlaslantern_flutter/compendium/presentation/entry_facts.dart';
import 'package:atlaslantern_flutter/features/settings/domain/regional_settings.dart';
import 'package:atlaslantern_flutter/features/settings/provider/regional_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../rules/fondamenta_helpers.dart';
import 'equipment_helpers.dart';

void main() {
  final objects = {for (final e in packEntries('objects_srd.json', 'item')) e.id: e};
  final packs = objects.values.where(isPack).toList();
  final langs = packEntries('languages_srd.json', 'language');

  test('dotazioni: le 7 della tabella SRD (OBJ029-035), nessun doppione fra gli oggetti', () {
    expect(packs.map((e) => e.id), ['OBJ029', 'OBJ030', 'OBJ031', 'OBJ032', 'OBJ033', 'OBJ034', 'OBJ035']);
    expect(objects.values.map((e) => e.name['it']).toSet().length, objects.length);
    for (final p in packs) {
      expect(isInventoryItem(p), isTrue);
      expect(p.text['it'], startsWith('Una dotazione da'), reason: p.id);
      expect(p.text['en'], contains('Pack contains the following items'), reason: p.id);
    }
  });

  test('contenuto: oggetti esistenti, il primo è un contenitore, peso = somma (tabella EN)', () {
    for (final p in packs) {
      final contents = (p.data['contents'] as List).cast<Map>();
      expect(objects[contents.first['id']]!.data['category'], 'container', reason: p.id);
      var sum = 0.0;
      for (final c in contents) {
        final o = objects[c['id']];
        expect(o, isNotNull, reason: '${p.id}: ${c['id']}');
        expect(o!.isApproved, isTrue, reason: '${p.id}: ${c['id']} non approvato');
        sum += (o.data['weightLb'] as num) * (c['count'] as num);
      }
      expect(sum, p.data['weightLb'], reason: p.id);
    }
    // Valori della tabella SRD EN (prezzo in mo, peso in lb).
    final table = <String, (int, num)>{
      for (final p in packs) p.id: ((p.data['priceCp'] as int) ~/ 100, p.data['weightLb'] as num),
    };
    expect(table, {
      'OBJ029': (12, 55), 'OBJ030': (39, 39), 'OBJ031': (10, 55), 'OBJ032': (40, 58.5),
      'OBJ033': (33, 29), 'OBJ034': (16, 42), 'OBJ035': (40, 22),
    });
    expect(((objects['OBJ030']!.data['contents'] as List).first as Map)['id'], 'OBJ047'); // diplomatico: nel forziere
  });

  test('lingue: 10 standard e 9 rare come le tabelle SRD; d12 da 1 a 12 senza buchi', () {
    expect(langs.map((e) => e.id), [for (var i = 1; i <= 19; i++) 'LNG${'$i'.padLeft(3, '0')}']);
    expect(langs.where((e) => e.data['rarity'] == 'standard').length, 10);
    expect(langs.where((e) => e.data['rarity'] == 'rare').length, 9);
    final faces = <int>[];
    for (final e in langs.where((e) => e.data['roll'] != null)) {
      final r = e.data['roll'] as Map;
      for (var f = r['min'] as int; f <= (r['max'] as int); f++) {
        faces.add(f);
      }
    }
    expect(faces..sort(), [for (var i = 1; i <= 12; i++) i]);
    final common = langs.firstWhere((e) => e.id == 'LNG001');
    expect(common.data, containsPair('everyCharacter', true));
    expect(langs.firstWhere((e) => e.data['code'] == 'primordial').text['it'], contains('Aquan, Auran, Ignan e Terran'));
    expect(langs.every((e) => CompendiumCategory.of(e) == CompendiumCategory.rules), isTrue);
    expectFolderSource('languages', langs);
  });

  // 23/12/2026: il proprietario ha approvato le 26 voci (OBJ029–035, LNG001–019).
  test('approvate il 23/12/2026: le 26 voci le vede anche un ospite', () async {
    expectAllApproved([...packs, ...langs]);
    final guest = await guestIds();
    expect(guest.where((id) => id.startsWith('LNG')).length, 19);
    expect(guest.containsAll(packs.map((e) => e.id)), isTrue);
    expect(guest.where((id) => id.startsWith('OBJ')).length, 118); // + 24 cavalcature, veicoli e navi (29/12/2026)
  });

  test('scheda: contenuto della dotazione e d12 della lingua', () async {
    final l10n = await l10nFor('it');
    const f = AtlasFormats(RegionalSettings(), 'it');
    String? nameOf(String id) => objects[id]?.name['it'];
    Map<String, String> facts(CompendiumEntry e) => {for (final (k, v) in entryFacts(l10n, e, f, nameOf: nameOf)) k: v};
    final burglar = facts(objects['OBJ034']!);
    expect(burglar['Categoria'], 'Dotazione');
    expect(burglar['Prezzo'], '16 mo');
    expect(burglar['Peso'], '21 kg');
    expect(burglar['Contenuto'], startsWith('Zaino, Sfere metalliche, Campana, 10 × Candela, Piede di porco'));
    final dwarvish = facts(langs.firstWhere((e) => e.id == 'LNG009'));
    expect(dwarvish['Tipo'], 'Lingua standard');
    expect(dwarvish['Tiro su 1d12'], '3–4');
    expect(facts(langs.first)['Tiro su 1d12'], '—');
    final abyssal = facts(langs.firstWhere((e) => e.id == 'LNG011'));
    expect(abyssal, {'Tipo': 'Lingua rara'});
  });
}
