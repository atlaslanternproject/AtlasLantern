// RICERCA OVUNQUE (mockup 28/12/2026) — prove della parte senza schermate:
// - il testo delle classi diviso in parti si rimette insieme identico (class_text.dart);
// - i risultati sui nomi restano quelli di prima e vengono prima (global_search.dart);
// - "Anche nel testo" trova la frase e la parte della classe (text_search.dart);
// - filtri per classe e categoria; l'OSPITE trova solo voci SRD approvate.
// Se una prova fallisce: guardare il file indicato accanto.
import 'dart:io';

import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/compendium/data/pack_store.dart';
import 'package:atlaslantern_flutter/compendium/domain/class_keys.dart';
import 'package:atlaslantern_flutter/compendium/domain/class_text.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_category.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_entry.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_pack.dart';
import 'package:atlaslantern_flutter/compendium/domain/global_search.dart';
import 'package:atlaslantern_flutter/compendium/domain/search_index.dart';
import 'package:atlaslantern_flutter/compendium/domain/text_search.dart';
import 'package:flutter_test/flutter_test.dart';

Future<CompendiumData> realData() => CompendiumRepository(
      loadAsset: (p) async => File(p).readAsStringSync(),
      store: MemoryPackStore(),
      includePrivate: false,
    ).load();

CompendiumEntry spell(String id, String it, String text, {EntrySource source = EntrySource.srd52}) => CompendiumEntry(
      id: id,
      slug: 'spell.$id',
      type: 'spell',
      source: source,
      status: EntryStatus.approvata,
      version: 1,
      name: {'it': it, 'en': it},
      text: {'it': text},
      data: const {'level': 1, 'classes': ['wizard']},
    );

void main() {
  late CompendiumData data;
  late List<CompendiumEntry> all;
  setUpAll(() async {
    data = await realData();
    all = data.guestVisible;
  });

  test('class_text: le parti coprono tutto il testo, uguali in italiano e inglese', () {
    for (final e in all.where((e) => e.type == 'class' || e.type == 'subclass')) {
      final parts = {for (final l in ['it', 'en']) l: splitClassText(e.text[l]!)};
      for (final MapEntry(key: lang, value: c) in parts.entries) {
        final s = c.sections;
        expect(s, isNotEmpty, reason: '${e.id} $lang');
        expect(c.introEnd, s.first.start, reason: '${e.id} $lang');
        for (var i = 0; i + 1 < s.length; i++) {
          expect(s[i].end, s[i + 1].start, reason: '${e.id} $lang ${s[i].title}');
        }
        expect(s.last.end, c.text.length);
        // Rimettendo insieme le parti il testo è identico.
        expect(c.text.substring(0, c.introEnd) + s.map((x) => c.text.substring(x.start, x.end)).join(), e.text[lang]);
      }
      expect(parts['it']!.features.length, parts['en']!.features.length, reason: e.id);
      expect(parts['it']!.options.length, parts['en']!.options.length, reason: e.id);
    }
    final warlock = splitClassText(all.firstWhere((e) => e.id == 'CLS012').text['it']!);
    expect(warlock.options.length, 28);
    expect(warlock.features.first.title, 'Suppliche occulte');
    expect(warlock.features.first.level, 1);
    expect(warlock.options.map((o) => o.title), contains('Vista del diavolo'));
    expect(splitClassText(all.firstWhere((e) => e.id == 'CLS011').text['it']!).options.length, 10);
    expect(splitClassText(all.firstWhere((e) => e.id == 'CLS001').text['it']!).options, isEmpty);
  });

  test('class_keys: ogni classe ha la sua parola, uguale allo slug', () {
    for (final e in all.where((e) => e.type == 'class')) {
      expect('class.${classKeyById[e.id]}', e.slug);
    }
    final berserker = all.firstWhere((e) => e.id == 'SCL001');
    expect(classKeysOf(berserker), {'barbarian'});
  });

  test('nomi: risultati di prima, nello stesso ordine e prima di quelli nel testo', () {
    final names = SearchIndex(all);
    final before = names.search('fireball').map((e) => e.id).toList();
    final groups = globalSearch('fireball', names: names);
    expect([for (final g in groups.values) for (final r in g) r.entry.id], before);
    final withText = globalSearch('fireball', names: names, texts: TextSearchIndex(all, 'it'));
    expect(withText.keys.first, SearchGroup.inName);
    expect(withText[SearchGroup.inName]!.map((r) => r.entry.id).toList(), before);
  });

  test('anche nel testo: frase con la parola, parte della classe, solo Warlock', () {
    final names = SearchIndex(all);
    final texts = TextSearchIndex(all, 'it');
    final groups = globalSearch('oscurità', names: names, texts: texts, scope: const SearchScope(classKey: 'warlock'));
    final inText = groups[SearchGroup.inText]!;
    final devil = inText.where((r) => r.hit?.section?.title == 'Vista del diavolo').single;
    expect(devil.entry.id, 'CLS012');
    expect(devil.hit!.match.toLowerCase(), 'oscurità');
    // Solo voci del Warlock: la classe, le sue sottoclassi, i suoi incantesimi.
    for (final r in [for (final g in groups.values) ...g]) {
      expect(classKeysOf(r.entry), contains('warlock'), reason: r.entry.id);
    }
    // Parole troppo corte: niente ricerca nel testo.
    expect(texts.search('di'), isEmpty);
  });

  test('categoria: le sottoclassi contano come Classi', () {
    final names = SearchIndex(all);
    final r = globalSearch('berserker', names: names, scope: const SearchScope(category: CompendiumCategory.classes));
    expect(r.values.expand((g) => g).map((x) => x.entry.id), contains('SCL001'));
    expect(searchCategoryOf(all.firstWhere((e) => e.id == 'SCL001')), CompendiumCategory.classes);
  });

  test('ospite: solo voci SRD approvate, anche dentro i testi', () {
    final srd = CompendiumPack(pack: 'spells', source: EntrySource.srd52, version: 1, entries: [
      spell('SPL001', 'Dardo incantato', 'Tre dardi di forza magica.'),
    ]);
    final secret = CompendiumPack(pack: 'privato.spells', source: EntrySource.privato, version: 1, entries: [
      spell('PRV001', 'Incanto del manuale', 'Un dardo segreto del manuale.', source: EntrySource.privato),
    ]);
    final guest = CompendiumData([srd, secret]).guestVisible;
    final r = globalSearch('dardo', names: SearchIndex(guest), texts: TextSearchIndex(guest, 'it'));
    final found = {for (final g in r.values) for (final x in g) x.entry.id};
    expect(found, {'SPL001'});
    expect(found.every((id) => guest.firstWhere((e) => e.id == id).source == EntrySource.srd52), isTrue);
    // Con i pacchetti veri: nessun risultato fuori SRD.
    final real = globalSearch('fuoco', names: SearchIndex(all), texts: TextSearchIndex(all, 'it'));
    for (final x in real.values.expand((g) => g)) {
      expect(x.entry.source, EntrySource.srd52);
      expect(x.entry.isApproved, isTrue);
    }
  });
}
