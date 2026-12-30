// Test del compendio: ricerca IT/EN/alias/ID con errori di battitura, istanze con
// conflitti, caricamento (pacchetto rovinato saltato), aggiornamenti da Hosting.
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/compendium/data/pack_store.dart';
import 'package:atlaslantern_flutter/compendium/data/pack_updater.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_entry.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_pack.dart';
import 'package:atlaslantern_flutter/compendium/domain/entry_instance.dart';
import 'package:atlaslantern_flutter/compendium/domain/pack_validator.dart';
import 'package:atlaslantern_flutter/compendium/domain/search_index.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

Future<String> _asset(String path) async => File(path).readAsString();

/// Voci di tutti i pacchetti dell'app, dal manifest (F4: gli oggetti entrano una
/// categoria alla volta, così il numero non va riscritto a ogni passo).
int _allEntries() => ((jsonDecode(File('assets/compendium/manifest.json').readAsStringSync()) as Map)['packs'] as Map)
    .values
    .fold<int>(0, (n, p) => n + ((p as Map)['entries'] as int));

void main() {
  late CompendiumData data;
  setUpAll(() async {
    data = await CompendiumRepository(loadAsset: _asset, store: MemoryPackStore()).load();
  });

  group('ricerca', () {
    late SearchIndex idx;
    // Come l'app (compendium_providers.dart): i dati di tiro (spell_action) non sono voci da cercare.
    setUpAll(() => idx = SearchIndex(data.visible(includeDrafts: true).where((e) => e.type != 'spell_action')));

    test('italiano, inglese, ID, accenti', () {
      expect(idx.search('palla di fuoco').first.name['en'], 'Fireball');
      expect(idx.search('fireball').first.name['it'], 'Palla di fuoco');
      expect(idx.search('cnd012').first.name['it'], 'Prono');
      expect(idx.search('privo di sensi').first.id, 'CND011');
    });

    test('errori di battitura', () {
      expect(idx.search('pala di fuoco').map((e) => e.name['en']), contains('Fireball'));
      expect(idx.search('firebal').map((e) => e.name['en']), contains('Fireball'));
      expect(idx.search('paralizato').map((e) => e.id), contains('CND009'));
    });

    test('nomi SRD diversi dal nostro: alias cercabili (09/12/2026)', () {
      expect(idx.search('capanna').first.id, 'SPL133'); // Piccolo rifugio
      expect(idx.search('tiny hut').first.id, 'SPL133');
      expect(idx.search('mano arcana').first.id, 'SPL244');
    });

    test('alias scritti a mano', () {
      const e = CompendiumEntry(
          id: 'SPL999', slug: 'spell.x', type: 'spell', source: EntrySource.srd52,
          status: EntryStatus.approvata, version: 1, name: {'it': 'Palla', 'en': 'Ball'},
          aliases: {'it': ['pdf']});
      expect(SearchIndex([e]).search('pdf').single.id, 'SPL999');
    });
  });

  test('l\'app normale vede solo le approvate', () {
    // 10/12/2026: il proprietario ha approvato tutte le voci SRD fino alla v0.73.0
    // (339 incantesimi, 15 condizioni, 42 fondamenta F1, 37 regole REG F2, 87 oggetti F4).
    // 23/12/2026: approvate anche 119 voci di equipaggiamento e regole REG038-050 → 639.
    // 23/12/2026: approvate anche 7 dotazioni e 19 lingue → 665.
    // 24/12/2026: approvati anche 17 talenti, 4 background e REG051-055 → 691.
    // 24/12/2026 (v0.92.1): approvati anche 80 dati di tiro, 9 specie e REG056-064 → 789;
    // 26/12/2026 (v0.98): 12 classi, 12 sottoclassi e REG065-067 → 816.
    // 29/12/2026 (v0.111): REG071-140 tranne 7 da confermare (63 regole) → 879.
    // 29/12/2026 (v0.112): glossario, 152 termini su 154 → 1031.
    // Le voci nuove resteranno bozze finché non le approva nella revisione.
    // 29/12/2026 (v0.113): 24 oggetti, 10 tabelle, REG142-144 → 1068.
    // 29/12/2026 (v0.114): 102 creature CRE → 1170.
    // 29/12/2026 (v0.116): 74 dati di tiro nuovi approvati (SAZ081-171 tranne 17 da confermare) → 1244.
    // 30/12/2026: approvate le ultime 11 regole, 2 termini e 17 dati di tiro → 1274; poi REG145-148 → 1278.
    expect(data.visible(includeDrafts: false).length, 1278);
    expect(data.visible(includeDrafts: true).length, _allEntries());
    expect(_allEntries(), greaterThan(433));
  });

  test('nomi in più dal pacchetto privato: si cercano, la voce non cambia; mai nei pubblici', () {
    final base = data.byId['SPL133']!;
    final priv = CompendiumPack(
      pack: 'spells_privato',
      source: EntrySource.privato,
      version: 1,
      entries: const [],
      extraAliases: const {
        'SPL133': {'it': ['Nome privato di prova']},
      },
    );
    final merged = CompendiumData([...data.packs, priv]);
    expect(SearchIndex(merged.visible(includeDrafts: false)).search('nome privato di prova').first.id, 'SPL133');
    expect(merged.byId['SPL133']!.name, base.name);
    expect(merged.byId['SPL133']!.text, base.text);
    expect(CompendiumPack.fromJson(priv.toJson()).extraAliases, priv.extraAliases);
    final public = CompendiumPack(
      pack: 'spells', source: EntrySource.srd52, version: 1, entries: const [],
      attribution: srd52Attribution, extraAliases: priv.extraAliases);
    expect(validatePack(public, public: true), contains(contains('extraAliases')));
  });

  group('istanze', () {
    CompendiumEntry spell(int v, int feet) => CompendiumEntry(
        id: 'SPL162', slug: 'spell.fireball', type: 'spell', source: EntrySource.srd52,
        status: EntryStatus.approvata, version: v, name: const {'it': 'Palla di fuoco', 'en': 'Fireball'},
        data: {'level': 3, 'range': {'feet': feet}});

    test('correzione del catalogo senza conflitti arriva da sola', () {
      const i = EntryInstance(ref: 'SPL162', refVersion: 1, overrides: {'name.it': 'La mia palla'}, baseValues: {'name.it': 'Palla di fuoco'});
      expect(i.conflictsWith(spell(2, 160)), isEmpty);
      final next = i.acceptUpdate(spell(2, 160));
      expect(next.refVersion, 2);
      expect(next.valueOf(spell(2, 160), 'data.range.feet'), 160);
      expect(next.valueOf(spell(2, 160), 'name.it'), 'La mia palla');
    });

    test('se tocca un campo cambiato a mano chiede (mai in silenzio)', () {
      const i = EntryInstance(ref: 'SPL162', refVersion: 1, overrides: {'data.range.feet': 120}, baseValues: {'data.range.feet': 150});
      expect(i.conflictsWith(spell(2, 160)), ['data.range.feet']);
      expect(i.acceptUpdate(spell(2, 160), keepMine: {'data.range.feet'}).overrides['data.range.feet'], 120);
      expect(i.acceptUpdate(spell(2, 160)).overrides, isEmpty); // tenuto il catalogo
    });
  });

  group('caricamento e aggiornamenti', () {
    test('pacchetto salvato rovinato: si usa quello dell\'app', () async {
      final store = MemoryPackStore()..packs['spells'] = '{rotto';
      final d = await CompendiumRepository(loadAsset: _asset, store: store).load();
      expect(d.byId.length, _allEntries());
    });

    test('aggiornamento: solo se sha256 giusto e al massimo una volta al giorno', () async {
      final pack = jsonDecode(File('assets/compendium/conditions_srd.json').readAsStringSync()) as Map<String, Object?>;
      // Una versione più nuova di quella nell'app (29/12/2026: non più "2" fisso).
      final next = (pack['version']! as int) + 1;
      final newer = CompendiumPack.fromJson({...pack, 'version': next});
      final bytes = utf8.encode(jsonEncode(newer.toJson()));
      String sha = sha256.convert(bytes).toString();
      var calls = 0;
      Future<List<int>> fetch(Uri u) async {
        calls++;
        if (u.path.endsWith('manifest.json')) {
          return utf8.encode(jsonEncode({'packs': {'conditions': {'file': 'c.json', 'version': next, 'sha256': sha}}}));
        }
        return bytes;
      }
      final store = MemoryPackStore();
      final now = DateTime(2026, 12, 8, 10);
      sha = 'sbagliato';
      // Voci pubbliche già nell'app: i collegamenti verso altri pacchetti sono validi (29/12/2026).
      final bundled = await CompendiumRepository(loadAsset: _asset, store: MemoryPackStore()).load();
      final u = PackUpdater(store: store, fetch: fetch, knownIds: bundled.byId.keys.toSet());
      expect(await u.check({'conditions': 1}, now: now), UpdateResult.upToDate);
      expect(store.packs, isEmpty); // impronta sbagliata: scartato
      expect(await u.check({'conditions': 1}, now: now.add(const Duration(hours: 2))), UpdateResult.skippedRecently);
      sha = sha256.convert(bytes).toString();
      expect(await u.check({'conditions': 1}, now: now.add(const Duration(days: 1))), UpdateResult.updated);
      expect(calls, 4);
      final d = await CompendiumRepository(loadAsset: _asset, store: store).load();
      expect(d.versions['conditions'], next);
    });

    test('rete assente: resta il pacchetto di prima', () async {
      final store = MemoryPackStore();
      final u = PackUpdater(store: store, fetch: (_) async => throw const SocketException('offline'));
      expect(await u.check({'spells': 1}), UpdateResult.failed);
      expect(store.packs, isEmpty);
    });
  });
}
