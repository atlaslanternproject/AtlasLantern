// Oggetti SRD (F4, 09/12/2026): sorgenti a cartelle, pacchetto, prezzi, pesi e filtri.
// Se fallisce: tool/compendium/source/objects/ (poi dart run tool/build_compendium.dart),
// compendium/domain/item_price.dart o entry_filters.dart.
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/compendium/domain/compendium_entry.dart';
import 'package:atlaslantern_flutter/compendium/domain/entry_filters.dart';
import 'package:atlaslantern_flutter/compendium/domain/item_price.dart';
import 'package:atlaslantern_flutter/core/format/atlas_formats.dart';
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';
import '../rules/fondamenta_helpers.dart';

const _src = 'tool/compendium/source/objects';

/// Dotazioni (24/12/2026): categoria 'pack', da approvare (test in packs_test.dart).
const _packs = ['OBJ029', 'OBJ030', 'OBJ031', 'OBJ032', 'OBJ033', 'OBJ034', 'OBJ035'];

void main() {
  final items = packEntries('objects_srd.json', 'item');
  // Tabelle dell'equipaggiamento (29/12/2026): stesse cartelle, tipo equipment_table.
  final tables = packEntries('objects_srd.json', 'equipment_table');

  test('una cartella per oggetto con testi.json e dati.json, nome = id', () {
    final dirs = Directory(_src).listSync().whereType<Directory>().toList();
    expect(dirs.length, items.length + tables.length);
    for (final d in dirs) {
      final name = d.uri.pathSegments.where((s) => s.isNotEmpty).last;
      final dati = jsonDecode(File('${d.path}/dati.json').readAsStringSync()) as Map;
      final testi = jsonDecode(File('${d.path}/testi.json').readAsStringSync()) as Map;
      expect(name, startsWith('${(dati['id'] as String).toLowerCase()}_'), reason: name);
      expect((testi['text'] as Map)['it'], isNotEmpty, reason: name);
      expect((testi['text'] as Map)['en'], isNotEmpty, reason: name);
    }
  });

  test('ogni oggetto: tipo item, categoria nota, icona, prezzo e peso; dotazioni solo OBJ029-035', () {
    expect(items, isNotEmpty);
    for (final e in items) {
      expect(e.source, EntrySource.srd52);
      expect(_packs.contains(e.id) ? [packCategory] : [...itemCategoryCodes, ...vehicleCategoryCodes], contains(e.data['category']), reason: e.id);
      // Cavalcature, veicoli e navi (29/12/2026): l'icona del loro gruppo (data.icon, EQG).
      expect(File('assets/models/items/${e.data['icon'] ?? e.id}.png').existsSync(), isTrue, reason: e.id);
      expect(e.data['priceCp'], isA<int>(), reason: e.id);
      expect(e.data['weightLb'], isA<num>(), reason: e.id);
    }
  });

  test('forziere: 25 lb = 12,5 kg (SRD, decisione del proprietario)', () {
    final chest = items.firstWhere((e) => e.id == 'OBJ047');
    expect(chest.data['weightLb'], 25);
    expect(formatWeight(25), '12,5 kg');
  });

  test('prezzo nella moneta del manuale e cambio', () {
    expect(priceCoin(2500), Coin.gp);
    expect(priceIn(2500, Coin.gp), 25);
    expect(priceCoin(40), Coin.sp);
    expect(priceCoin(5), Coin.cp);
    expect(priceIn(2500, Coin.pp), 2.5);
    expect(priceIn(2500, Coin.cp), 2500);
  });

  test('fasce di prezzo e peso', () {
    CompendiumEntry item(int cp, num lb) => CompendiumEntry(id: 'OBJ999', slug: 'item.x', type: 'item',
        source: EntrySource.srd52, status: EntryStatus.approvata, version: 1, name: const {'en': 'X'},
        data: {'category': 'utility', 'priceCp': cp, 'weightLb': lb, 'consumable': false, 'attunement': false});
    expect(priceBandOf(item(100, 0)), 'cheap');
    expect(priceBandOf(item(2500, 0)), 'mid');
    expect(priceBandOf(item(2501, 0)), 'costly');
    expect(weightBandOf(item(1, 0)), 'none');
    expect(weightBandOf(item(1, 2)), 'light');
    expect(weightBandOf(item(1, 10)), 'mid');
    expect(weightBandOf(item(1, 25)), 'heavy');
  });

  test('filtri degli oggetti: si combinano e si salvano', () {
    const f = EntryFilters(itemCategory: 'container', weightBand: 'heavy', consumable: false, attunement: false);
    final hits = items.where(f.matches).map((e) => e.id).toList();
    expect(hits, contains('OBJ047')); // forziere 25 lb
    expect(hits, isNot(contains('OBJ094'))); // zaino 5 lb
    expect(f.active, 4);
    expect(EntryFilters.fromMap(f.toMap()), f);
    expect(EntryFilters.fromMap({'priceBand': 'rotto'}).priceBand, isNull);
  });

  test("luci: durata dall'SRD, lampade e lanterne collegate all'olio", () {
    final lights = {for (final e in items.where((e) => e.data['use'] == 'light')) e.id: e};
    expect((lights['OBJ090']!.data['light'] as Map)['minutes'], 60); // torcia 1 ora
    expect((lights['OBJ018']!.data['light'] as Map)['minutes'], 60); // candela 1 ora
    for (final id in ['OBJ051', 'OBJ052', 'OBJ053']) {
      expect((lights[id]!.data['light'] as Map)['minutes'], 360, reason: id); // 6 ore con un'ampolla
      expect(lights[id]!.links, contains('OBJ063'), reason: id);
    }
    expect((lights['OBJ052']!.data['light'] as Map)['shape'], 'cone');
  });

  test('consumabili: munizioni a lotti con il loro contenitore, pozione e pergamene magiche', () {
    final c = {for (final e in items.where((e) => e.data['category'] == 'consumable')) e.id: e};
    expect(c.length, 14);
    expect(c.values.every((e) => e.data['consumable'] == true), isTrue);
    expect(c['OBJ058']!.data['quantity'], 20); // frecce
    expect(c['OBJ058']!.links, contains('OBJ036')); // nella faretra
    expect(c['OBJ059']!.links, contains('OBJ028')); // quadrelli nella custodia
    expect(c['OBJ062']!.data['quantity'], 50); // aghi
    expect(c['OBJ072']!.data['rarity'], 'common'); // pozione di guarigione
    expect(c['OBJ072']!.text['en'], contains('2d4 + 2'));
    expect(c['OBJ072']!.data['healing'], '2d4+2'); // la formula mostrata quando la usi
    expect(c['OBJ068']!.data['spellLevel'], 1);
    expect(c['OBJ069']!.data['spellLevel'], 0);
    expect(c['OBJ069']!.text['en'], contains('DC is 13'));
  });

  test('focus: 12 voci, ognuno dice per quali classi vale', () {
    final f = {for (final e in items.where((e) => e.data['category'] == 'focus')) e.id: e};
    expect(f.length, 12);
    for (final e in f.values) {
      expect(e.data['focusFor'], isNotEmpty, reason: e.id);
    }
    expect(f['OBJ040']!.data['focusFor'], ['sorcerer', 'warlock', 'wizard']); // arcano, bastone
    expect(f['OBJ040']!.data['alsoWeapon'], 'quarterstaff');
    expect(f['OBJ082']!.data['focusFor'], ['cleric', 'paladin']); // simbolo sacro, amuleto
    expect(f['OBJ013']!.data['focusFor'], hasLength(8)); // borsa per componenti
  });

  test('attrezzatura: 24 voci, cariche e lunghezze dalla tabella SRD', () {
    final u = {for (final e in items.where((e) => e.data['category'] == 'utility')) e.id: e};
    expect(u.length, 24);
    expect(u['OBJ012']!.data['charges'], 10); // borsa del guaritore: 10 usi
    expect(u['OBJ012']!.text['en'], contains('ten uses'));
    expect(u['OBJ009']!.data['lengthFt'], 10); // asta
    expect(u['OBJ087']!.data['quantity'], 10); // spuntoni di ferro
    expect(u['OBJ025']!.text['en'], contains('DC 20 Strength')); // corda
  });

  test('vestiti e campo: 14 voci; in tutto 87 oggetti in 6 categorie più 7 dotazioni e 24 cavalcature, veicoli e navi', () {
    expect(items.where((e) => e.data['category'] == 'camp').length, 14);
    expect(items.length, 118);
    final byCat = <String, int>{};
    for (final e in items) {
      byCat.update(e.data['category'] as String, (n) => n + 1, ifAbsent: () => 1);
    }
    expect(byCat, {'container': 16, 'light': 7, 'consumable': 14, 'focus': 12, 'utility': 24, 'camp': 14, 'pack': 7, 'mount': 8, 'vehicle': 9, 'ship': 7});
    final mapCase = items.firstWhere((e) => e.id == 'OBJ027'); // custodia per mappe o pergamene
    expect(mapCase.links, containsAll(['OBJ021', 'OBJ070'])); // carta e pergamena
  });
}
