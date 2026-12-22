// Test del compendio: i pacchetti dentro l'app sono validi, aggiornati rispetto alle
// sorgenti (nessuno li ha scritti a mano) e il manifest ha le impronte giuste.
// Se fallisce: lanciare `dart run tool/build_compendium.dart` e leggere i problemi.
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/compendium/domain/compendium_entry.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_pack.dart';
import 'package:atlaslantern_flutter/compendium/domain/pack_validator.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../tool/compendium/pack_builder.dart';

CompendiumPack _read(String file) => CompendiumPack.fromJson(
    jsonDecode(File('assets/compendium/$file').readAsStringSync()) as Map<String, Object?>);

void main() {
  final manifest = jsonDecode(File('assets/compendium/manifest.json').readAsStringSync())['packs'] as Map;

  test('ogni pacchetto è valido (controlli dello script) e pubblico solo SRD', () {
    final packs = [for (final v in manifest.values) _read((v as Map)['file'] as String)];
    final known = {for (final p in packs) ...p.entries.map((e) => e.id)};
    for (final p in packs) {
      expect(validatePack(p, public: true, knownIds: known), isEmpty, reason: p.pack);
      expect(p.entries.every((e) => e.source == EntrySource.srd52), isTrue);
      expect(p.attribution, contains('Creative Commons Attribution 4.0'));
    }
  });

  test('il manifest ha versione, numero di voci e sha256 giusti', () {
    for (final MapEntry(:key, :value) in manifest.entries) {
      final info = value as Map;
      final bytes = File('assets/compendium/${info['file']}').readAsBytesSync();
      expect(sha256.convert(bytes).toString(), info['sha256'], reason: '$key: rilanciare lo script');
      final p = _read(info['file'] as String);
      expect(p.version, info['version']);
      expect(p.entries.length, info['entries']);
    }
  });

  test('i pacchetti coincidono con le sorgenti (mai scritti a mano)', () {
    final reviews = readReviews(File('tool/compendium/reviews.json'));
    for (final f in Directory('tool/compendium/source').listSync().whereType<File>()) {
      final source = jsonDecode(f.readAsStringSync()) as Map<String, Object?>;
      final file = '${source['pack']}_srd.json';
      final built = buildPack(source, _read(file), reviews, file: file);
      expect(built.json, File('assets/compendium/$file').readAsStringSync(), reason: file);
    }
  });

  test('339 incantesimi SRD e 15 condizioni con ID = icone', () {
    expect(_read('spells_srd.json').entries.length, 339);
    final c = _read('conditions_srd.json').entries;
    expect(c.length, 15);
    for (final e in c) {
      expect(File('assets/models/items/${e.id}.png').existsSync(), isTrue, reason: e.id);
    }
    // Ordine alfabetico italiano del database originale = icone disegnate.
    expect(c.first.name['it'], 'Accecato');
    expect(c.firstWhere((e) => e.id == 'CND007').data['code'], 'exhaustion');
    expect(c.last.name['it'], 'Trattenuto');
  });

  test('lo script rifiuta voci non SRD, nomi fuori licenza e ID sbagliati', () {
    CompendiumEntry e(String id, {EntrySource s = EntrySource.srd52, String it = 'Disco', String type = 'condition'}) =>
        CompendiumEntry(
            id: id, slug: '$type.x$id', type: type, source: s, status: EntryStatus.bozza, version: 1,
            name: {'it': it, 'en': 'X'}, data: const {'code': 'x', 'effects': []});
    final bad = CompendiumPack(pack: 't', source: EntrySource.srd52, version: 1, attribution: 'CC', entries: [
      e('CND001', s: EntrySource.privato),
      e('CND002', it: 'Disco fluttante di Tenser'),
      e('SPL001'),
      e('CND004'),
      e('CND004'),
    ]);
    final p = validatePack(bad, public: true).join('\n');
    expect(p, contains('va nel privato'));
    expect(p, contains('Tenser'));
    expect(p, contains('ID non valido'));
    expect(p, contains('ID ripetuto'));
  });
}
