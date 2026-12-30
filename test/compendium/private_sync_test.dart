// Pacchetto privato (30/12/2026): contenuti che comparivano solo dopo più ricariche. Voci finte.
// - fuori lista, poi in lista: alla seconda apertura scarica, senza aspettare un giorno;
// - scaricamento interrotto dopo il manifest: alla riapertura riprende;
// - pacchetti nuovi: le voci compaiono senza riavvio, con un solo controllo;
// - 403, rete assente, impronta sbagliata, scrittura fallita: esito giusto e pacchetti di prima intatti;
// - file mancanti: si riprovano all'apertura dopo; ospite: copia ed esito cancellati.
// Se fallisce: lib/compendium/data/private_pack.dart, providers/compendium_providers.dart.
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/compendium/data/pack_store.dart';
import 'package:atlaslantern_flutter/compendium/data/private_pack.dart';
import 'package:atlaslantern_flutter/compendium/providers/compendium_providers.dart';
import 'package:atlaslantern_flutter/features/settings/data/account_preferences_sync.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

String _pack(int version) => jsonEncode({
      'pack': 'spells', 'source': 'privato', 'version': version,
      'entries': [
        {'id': 'SPL900', 'slug': 'spell.prova', 'type': 'spell', 'source': 'privato', 'status': 'approvata',
         'version': version, 'name': {'it': 'Prova $version', 'en': 'Test'},
         'data': {'level': 1, 'school': 'evocation', 'classes': ['wizard'], 'castingTime': 'action',
           'range': {'kind': 'self'}, 'components': ['v'], 'duration': 'Instantaneous', 'concentration': false, 'ritual': false}},
      ],
    });

class _Source implements PrivateSource {
  bool member = true;
  Object? memberError;
  bool goodSha = true;
  int failPackDownloads = 0;
  int failFileDownloads = 0;
  int memberChecks = 0;
  final pack = utf8.encode(_pack(2));
  final icon = utf8.encode('icona finta');

  @override
  Future<bool> isMember(String uid) async {
    memberChecks++;
    if (memberError case final e?) throw e;
    return member;
  }

  @override
  Future<List<int>> download(String file) async {
    if (file == 'manifest.json') {
      return utf8.encode(jsonEncode({
        'packs': {'spells': {'file': 'spells_privato.json', 'version': 2, 'sha256': goodSha ? sha256.convert(pack).toString() : 'x'}},
        'files': {'X001.png': {'sha256': sha256.convert(icon).toString(), 'bytes': icon.length}},
      }));
    }
    if (file == 'X001.png') {
      if (failFileDownloads-- > 0) throw const SocketException('rete');
      return icon;
    }
    if (failPackDownloads-- > 0) throw const SocketException('rete');
    return pack;
  }
}

/// Memoria che non riesce a scrivere i pacchetti (memoria piena).
class _FullStore extends MemoryPackStore {
  @override
  Future<void> write(String pack, String json) async {
    if (pack.startsWith('privato.spells')) throw const FileSystemException('memoria piena');
    return super.write(pack, json);
  }
}

void main() {
  final day = DateTime(2026, 12, 30, 10, 13);

  test('fuori lista, poi in lista: alla seconda apertura scarica, senza aspettare un giorno', () async {
    final store = MemoryPackStore();
    final src = _Source()..member = false;
    final sync = PrivatePackSync(store: store, source: src);
    expect((await sync.check('u1', now: day)).outcome, PrivateOutcome.notMember);
    src.member = true;
    final r = await sync.check('u1', now: day.add(const Duration(minutes: 2)));
    expect([r.outcome, r.packsChanged, r.entries], [PrivateOutcome.success, true, 1]);
  });

  test('scaricamento interrotto dopo il manifest: alla riapertura riprende', () async {
    final store = MemoryPackStore();
    final src = _Source()..failPackDownloads = 1;
    final sync = PrivatePackSync(store: store, source: src);
    expect((await sync.check('u1', now: day)).outcome, PrivateOutcome.network);
    expect(await store.lastCheck(scope: 'privato'), isNull, reason: 'ora non salvata');
    expect((await sync.check('u1', now: day.add(const Duration(seconds: 30)))).outcome, PrivateOutcome.success);
    expect(store.packs['privato.spells'], isNotNull);
  });

  test('403, rete assente, impronta sbagliata, scrittura fallita: esito giusto e pacchetti di prima intatti', () async {
    Future<(PrivateOutcome, MemoryPackStore)> run(_Source src, [MemoryPackStore? s]) async {
      final store = (s ?? MemoryPackStore())..packs['privato.spells'] = _pack(1);
      final r = await PrivatePackSync(store: store, source: src).check('u1', now: day);
      return (r.outcome, store);
    }

    final cases = {
      PrivateOutcome.permissionDenied: await run(_Source()..memberError = FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied')),
      PrivateOutcome.network: await run(_Source()..failPackDownloads = 1),
      PrivateOutcome.badHash: await run(_Source()..goodSha = false),
      PrivateOutcome.storageFull: await run(_Source(), _FullStore()),
    };
    for (final MapEntry(key: want, value: (got, store)) in cases.entries) {
      expect(got, want);
      expect(store.packs['privato.spells'], _pack(1), reason: '$want: pacchetto di prima intatto');
      expect(await store.lastCheck(scope: 'privato'), isNull, reason: '$want: si riprova alla prossima apertura');
      expect((await readPrivateStatus(store)).outcome, want, reason: '$want: esito salvato');
    }
  });

  test('file che manca: pacchetti salvati, il file si riprova all\'apertura dopo', () async {
    final store = MemoryPackStore();
    final src = _Source()..failFileDownloads = 1;
    final sync = PrivatePackSync(store: store, source: src);
    expect((await sync.check('u1', now: day)).outcome, PrivateOutcome.success);
    expect(await store.lastCheck(scope: 'privato'), isNull);
    final again = await sync.check('u1', now: day.add(const Duration(minutes: 1)));
    expect([again.skipped, again.packsChanged, again.filesChanged], [false, false, true]);
    expect(await store.lastCheck(scope: 'privato'), isNotNull);
  });

  test('ospite: copia ed esito cancellati, niente voci private', () async {
    final store = MemoryPackStore()..packs['privato.spells'] = _pack(2);
    await savePrivateStatus(store, PrivateSyncStatus(PrivateOutcome.success, at: day, entries: 1));
    await forgetPrivatePacks(store);
    expect(store.packs, isEmpty);
    final data = await CompendiumRepository(loadAsset: (p) => File(p).readAsString(), store: store, includePrivate: false).load();
    expect(data.byId['SPL900'], isNull);
  });

  test('pacchetti nuovi: le voci compaiono senza riavvio, con un solo controllo', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final store = MemoryPackStore()..checks['public'] = DateTime.now(); // niente aggiornamenti pubblici
    final src = _Source();
    final c = ProviderContainer(overrides: [
      packStoreProvider.overrideWithValue(store),
      preferencesUidProvider.overrideWithValue('u1'),
      privateSourceProvider.overrideWithValue(src),
    ]);
    addTearDown(c.dispose);
    c.listen(compendiumProvider, (_, _) {});
    expect((await c.read(compendiumProvider.future)).byId['SPL900'], isNull);
    for (var i = 0; i < 200 && c.read(privateStatusProvider).outcome != PrivateOutcome.success; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    expect((await c.read(compendiumProvider.future)).byId['SPL900']?.name['it'], 'Prova 2');
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(src.memberChecks, 1, reason: 'il giro dopo la ricarica trova l\'ora salvata');
  });
}
