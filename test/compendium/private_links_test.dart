// PACCHETTO PRIVATO — tre difetti trovati il 29/12/2026, un test ciascuno (voci FINTE, nessun
// contenuto fuori SRD):
// 1. il controllo dell'app scartava in silenzio un pacchetto privato con collegamenti a voci SRD
//    o di un altro pacchetto privato (private_pack.dart, knownIds);
// 2. tool/build_compendium.dart --private non conosceva gli ID SRD e si fermava;
// 3. CompendiumData.versions: un "spells" privato prendeva il posto della versione del pubblico.
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/compendium/data/pack_store.dart';
import 'package:atlaslantern_flutter/compendium/data/private_pack.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

/// Voce finta privata che cita [links].
Map<String, Object?> _spell(String id, List<String> links) => {
      'id': id, 'slug': 'spell.prova_${id.toLowerCase()}', 'type': 'spell', 'source': 'privato', 'status': 'approvata',
      'version': 1, 'name': {'it': 'Prova $id', 'en': 'Test $id'}, 'links': links,
      'data': {'level': 1, 'school': 'evocation', 'classes': ['wizard'], 'castingTime': 'action',
        'range': {'kind': 'self'}, 'components': ['v'], 'duration': 'Instantaneous', 'concentration': false, 'ritual': false},
    };

String _pack(String name, List<Map<String, Object?>> entries) =>
    jsonEncode({'pack': name, 'source': 'privato', 'version': 2, 'entries': entries});

class _Source implements PrivateSource {
  _Source(this.files);
  final Map<String, String> files;

  @override
  Future<bool> isMember(String uid) async => true;

  @override
  Future<List<int>> download(String file) async {
    if (file == 'manifest.json') {
      return utf8.encode(jsonEncode({
        'packs': {
          for (final MapEntry(:key, :value) in files.entries)
            key: {'file': '${key}_privato.json', 'version': 2, 'sha256': sha256.convert(utf8.encode(value)).toString()},
        },
      }));
    }
    return utf8.encode(files[file.replaceAll('_privato.json', '')]!);
  }
}

void main() {
  test('1. app: collegamenti verso voci SRD e verso un altro pacchetto privato non scartano il pacchetto', () async {
    final store = MemoryPackStore();
    final src = _Source({
      'spells': _pack('spells', [_spell('SPL901', ['CND001', 'SPL902'])]), // CND001 = Accecato (SRD)
      'more': _pack('more', [_spell('SPL902', [])]),
    });
    final sync = PrivatePackSync(store: store, source: src, knownIds: {'CND001'});
    expect((await sync.check('u1', now: DateTime(2026, 12, 29))).packsChanged, isTrue);
    expect(await store.names(), containsAll(['privato.spells', 'privato.more']));
    // Senza conoscere le voci SRD il pacchetto con il collegamento non passa i controlli: dal
    // 30/12/2026 il controllo non riesce e non si scrive nessun pacchetto (si riprova dopo).
    final store2 = MemoryPackStore();
    final r = await PrivatePackSync(store: store2, source: src).check('u1', now: DateTime(2026, 12, 29));
    expect(r.outcome, PrivateOutcome.invalid);
    expect(await store2.names(), [privateStatusKey]);
    expect(await store2.lastCheck(scope: 'privato'), isNull);
  });

  test('2. build_compendium --private: i collegamenti a voci SRD non fermano la costruzione', () async {
    final tmp = Directory.systemTemp.createTempSync('atlas_privato_');
    addTearDown(() => tmp.deleteSync(recursive: true));
    final src = Directory('${tmp.path}/src')..createSync();
    final out = Directory('${tmp.path}/out')..createSync();
    final e = _spell('SPL901', ['CND001'])..remove('status')..remove('version');
    File('${src.path}/spells.json').writeAsStringSync(jsonEncode({'pack': 'spells', 'source': 'privato', 'entries': [e]}));
    final r = Process.runSync('dart', ['run', 'tool/build_compendium.dart', '--private', src.path, '--out', out.path], runInShell: true);
    expect(r.exitCode, 0, reason: '${r.stdout}\n${r.stderr}');
    expect(File('${out.path}/spells_privato.json').existsSync(), isTrue);
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('3. versioni per gli aggiornamenti: solo dei pacchetti pubblici', () async {
    final store = MemoryPackStore()..packs['privato.spells'] = jsonEncode({'pack': 'spells', 'source': 'privato', 'version': 999, 'entries': []});
    final data = await CompendiumRepository(loadAsset: (p) => File(p).readAsString(), store: store).load();
    final public = jsonDecode(File('assets/compendium/spells_srd.json').readAsStringSync()) as Map;
    expect(data.versions['spells'], public['version']);
  });
}
