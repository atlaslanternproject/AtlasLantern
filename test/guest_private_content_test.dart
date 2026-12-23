// BIBLIOTECA PER GLI OSPITI (22/12/2026) — i contenuti PRIVATI non si raggiungono, un
// test per ogni strada: ricerca, link diretto, dati rimasti sul dispositivo dopo
// l'uscita, file pubblici del sito. Se uno fallisce: compendium_repository.dart
// (guestVisible), compendium_providers.dart, private_pack.dart (forgetPrivatePacks),
// access_rules.dart (isGuestRoute).
import 'dart:convert';
import 'dart:io';

import 'package:atlaslantern_flutter/app/app_routes.dart';
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/compendium/data/pack_store.dart';
import 'package:atlaslantern_flutter/compendium/data/private_pack.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_entry.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_pack.dart';
import 'package:atlaslantern_flutter/compendium/domain/search_index.dart';
import 'package:atlaslantern_flutter/compendium/providers/compendium_providers.dart';
import 'package:atlaslantern_flutter/features/auth/access/access_rules.dart';
import 'package:atlaslantern_flutter/features/settings/data/account_preferences_sync.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

CompendiumEntry spell(String id, String it, {EntrySource source = EntrySource.srd52, bool approved = true}) =>
    CompendiumEntry(
      id: id,
      slug: 'spell.$id',
      type: 'spell',
      source: source,
      status: approved ? EntryStatus.approvata : EntryStatus.bozza,
      version: 1,
      name: {'it': it, 'en': it},
      data: const {'level': 1, 'school': 'evocation'},
    );

/// SRD approvata, SRD in bozza, privata; il pacchetto privato dà anche un nome in più a SPL001.
final srd = CompendiumPack(pack: 'spells', source: EntrySource.srd52, version: 1, entries: [
  spell('SPL001', 'Dardo incantato'),
  spell('SPL002', 'Bozza segreta', approved: false),
]);
final secret = CompendiumPack(
  pack: 'privato.spells',
  source: EntrySource.privato,
  version: 1,
  entries: [spell('PRV001', 'Incanto del manuale', source: EntrySource.privato)],
  extraAliases: const {
    'SPL001': {'it': ['Nome dal manuale']},
  },
);

List<String> ids(Iterable<CompendiumEntry> e) => [for (final x in e) x.id];

void main() {
  test('ricerca: l\'ospite non trova voci private, bozze né nomi presi dal manuale', () {
    final guest = SearchIndex(CompendiumData([srd, secret]).guestVisible);
    expect(ids(guest.search('Incanto del manuale')), isEmpty);
    expect(ids(guest.search('PRV001')), isEmpty);
    expect(ids(guest.search('Bozza segreta')), isEmpty);
    expect(ids(guest.search('Dardo')), ['SPL001']);
    // Il nome in più del pacchetto privato non serve all'ospite neanche se il pacchetto
    // fosse caricato per sbaglio (di solito non si carica: test qui sotto).
    expect(ids(guest.search('Nome dal manuale')), isEmpty);
    // Con l'accesso (e il pacchetto) lo stesso nome trova la voce.
    final member = SearchIndex(CompendiumData([srd, secret]).visible(includeDrafts: false));
    expect(ids(member.search('Nome dal manuale')), contains('SPL001'));
  });

  test('link diretto: l\'ospite apre solo la Biblioteca; revisione, schede e account portano all\'accesso', () {
    String? go(String path) => accessRedirect(AccessStatus.signedOut, path);
    expect(go(AppRoutes.compendium), isNull);
    expect(go(AppRoutes.compendiumCategory('spells')), isNull);
    for (final path in [
      AppRoutes.compendiumReviewEntry('PRV001'), // la Revisione mostra anche le voci private
      AppRoutes.compendiumReview,
      AppRoutes.groupList,
      AppRoutes.character('abc'),
      AppRoutes.home,
      AppRoutes.accountSettings,
      '/compendiumX', // non basta che l'indirizzo cominci con le stesse lettere
    ]) {
      expect(go(path), AppRoutes.login, reason: path);
    }
  });

  test('dati rimasti sul dispositivo: per l\'ospite il pacchetto privato non si legge e si cancella', () async {
    final store = MemoryPackStore();
    await store.write('privato.spells', jsonEncode(secret.toJson()));
    await store.setLastCheck(DateTime(2026, 12, 22), scope: 'privato');
    final c = ProviderContainer(overrides: [
      packStoreProvider.overrideWithValue(store),
      preferencesUidProvider.overrideWithValue(null), // ospite: nessun accesso
    ]);
    addTearDown(c.dispose);
    final data = await c.read(compendiumProvider.future);
    expect(data.byId.keys, isNot(contains('PRV001')));
    expect(data.byId.values.expand((e) => e.aliases.values.expand((a) => a)), isNot(contains('Nome dal manuale')));
    expect(ids(c.read(visibleCompendiumProvider).value!), isNot(contains('PRV001')));
    expect(await store.names(), isNot(contains('privato.spells'))); // cancellato
    // Al prossimo accesso il controllo del pacchetto privato riparte subito.
    expect((await store.lastCheck(scope: 'privato'))!.year, 1970);
  });

  test('con l\'accesso il pacchetto privato si legge ancora (il filtro vale solo per l\'ospite)', () async {
    final store = MemoryPackStore();
    await store.write('privato.spells', jsonEncode(secret.toJson()));
    final repo = CompendiumRepository(loadAsset: (_) async => jsonEncode(srd.toJson()), store: store);
    expect((await repo.load()).byId.keys, contains('PRV001'));
    final guestRepo =
        CompendiumRepository(loadAsset: (_) async => jsonEncode(srd.toJson()), store: store, includePrivate: false);
    expect((await guestRepo.load()).byId.keys, isNot(contains('PRV001')));
    expect(await forgetPrivatePacks(store), 1);
    expect(await forgetPrivatePacks(store), 0);
  });

  test('file pubblici del sito: negli asset e in web/ solo SRD, nessun pacchetto privato', () {
    final files = [
      for (final dir in ['assets', 'web'])
        ...Directory(dir).listSync(recursive: true).whereType<File>(),
    ];
    expect(files, isNotEmpty);
    for (final f in files) {
      final name = f.path.replaceAll('\\', '/').toLowerCase();
      expect(name.contains('privato') || name.contains('private'), isFalse, reason: name);
      if (!name.endsWith('.json')) continue;
      expect(f.readAsStringSync().contains('"privato"'), isFalse, reason: name);
    }
    // Ogni pacchetto del compendio dentro l'app è SRD, voce per voce.
    final packs = Directory('assets/compendium').listSync().whereType<File>().where((f) => f.path.endsWith('_srd.json'));
    expect(packs.length, bundledPacks.length);
    for (final f in packs) {
      final pack = CompendiumPack.fromJson(jsonDecode(f.readAsStringSync()) as Map<String, Object?>);
      expect(pack.source, EntrySource.srd52, reason: f.path);
      expect(pack.entries.every((e) => e.source == EntrySource.srd52), isTrue, reason: f.path);
      expect(pack.extraAliases, isEmpty, reason: f.path);
    }
  });
}
