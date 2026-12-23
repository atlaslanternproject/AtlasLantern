// Aiuto comune ai test dell'equipaggiamento (23/12/2026): sorgenti a cartelle uguali
// agli oggetti, voci tutte "da approvare" e invisibili agli ospiti.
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

/// Voci nuove: ancora da approvare (le approva il proprietario in Revisione).
void expectAllDrafts(List<CompendiumEntry> entries) {
  for (final e in entries) {
    expect(e.isApproved, isFalse, reason: '${e.id} approvata senza revisione');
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
