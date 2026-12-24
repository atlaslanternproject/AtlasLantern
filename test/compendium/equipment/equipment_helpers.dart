// Aiuto comune ai test dell'equipaggiamento (23/12/2026): sorgenti a cartelle uguali
// agli oggetti; approvate dal proprietario il 23/12/2026 (119 voci con REG038-050), quindi
// visibili anche agli ospiti come ogni voce SRD approvata.
// Se fallisce: rigenerare le sorgenti in tool/compendium/source/<pacchetto>/ e lanciare
// dart run tool/build_compendium.dart.
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/compendium/data/pack_store.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_entry.dart';
import 'package:flutter_test/flutter_test.dart';

/// Una cartella per voce (nome = id), testi IT ed EN presenti, tutto SRD.
void expectFolderSource(String pack, List<CompendiumEntry> entries) {
  final dirs = Directory('tool/compendium/source/$pack').listSync().whereType<Directory>().toList();
  expect(dirs.length, entries.length);
  for (final d in dirs) {
    final name = d.uri.pathSegments.where((s) => s.isNotEmpty).last;
    final dati = jsonDecode(File('${d.path}/dati.json').readAsStringSync()) as Map;
    final testi = jsonDecode(File('${d.path}/testi.json').readAsStringSync()) as Map;
    expect(name, startsWith('${(dati['id'] as String).toLowerCase()}_'), reason: name);
    expect(dati['source'], 'srd52', reason: name);
    expect((testi['name'] as Map)['it'], isNotEmpty, reason: name);
    expect((testi['name'] as Map)['en'], isNotEmpty, reason: name);
  }
}

/// Voci approvate dal proprietario in Revisione (23/12/2026), registrate in reviews.json.
void expectAllApproved(List<CompendiumEntry> entries) {
  final reviews = (jsonDecode(File('tool/compendium/reviews.json').readAsStringSync()) as Map)['reviews'] as Map;
  for (final e in entries) {
    expect(e.isApproved, isTrue, reason: '${e.id} non approvata');
    expect((reviews[e.id] as Map?)?['status'], 'approvata', reason: '${e.id} manca in reviews.json');
  }
}

/// Voci nuove (dotazioni e lingue, 24/12/2026): ancora da approvare, le approva il
/// proprietario in Revisione.
void expectAllDrafts(List<CompendiumEntry> entries) {
  final reviews = (jsonDecode(File('tool/compendium/reviews.json').readAsStringSync()) as Map)['reviews'] as Map;
  for (final e in entries) {
    expect(e.isApproved, isFalse, reason: '${e.id} approvata senza revisione');
    expect(reviews.containsKey(e.id), isFalse, reason: '${e.id} già in reviews.json');
  }
}

/// Voci che vede un ospite, dai pacchetti veri dell'app.
Future<Set<String>> guestIds() async {
  final repo = CompendiumRepository(
    loadAsset: (p) async => File(p).readAsStringSync(),
    store: MemoryPackStore(),
    includePrivate: false,
  );
  return {for (final e in (await repo.load()).guestVisible) e.id};
}
