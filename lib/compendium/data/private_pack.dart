// COMPENDIO — pacchetto PRIVATO (contenuti fuori SRD, Questionario 9, 08/12/2026).
// - Solo dopo l'accesso e solo per chi è nella lista del gruppo (groupMembers/{uid},
//   regole Firestore/Storage): mai negli asset, mai nel repository, mai su Hosting.
// - Al massimo un controllo al giorno: 1 lettura Firestore (sono nella lista?) +
//   il manifest su Storage + i pacchetti davvero più nuovi (impronta sha256 e
//   controlli come i pubblici). Se qualcosa va storto resta quello di prima.
// - Chi esce dalla lista perde anche la copia sul dispositivo.
// - Ospite (nessun accesso, 22/12/2026): forgetPrivatePacks cancella la copia rimasta
//   (uscita interrotta, sessione scaduta) prima di caricare il compendio.
// - Collegamenti (29/12/2026): una voce privata può citare voci SRD ([knownIds]) e voci di
//   altri pacchetti privati (scaricati ora o già salvati): prima si scarica tutto, poi si controlla.
// - File (29/12/2026): icone e mappe elencate in manifest['files'] (private_files.dart).
// Spento finché FeatureFlags.groupListPublished è false (regole non pubblicate).
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../domain/compendium_entry.dart';
import '../domain/compendium_pack.dart';
import '../domain/pack_validator.dart';
import 'compendium_repository.dart';
import 'pack_store.dart';
import 'pack_updater.dart';
import 'private_files.dart';

/// Cartella su Storage (uguale a storage.rules).
const String privateStorageFolder = 'compendium/privato/';

/// Dimensione massima di un file scaricato (se il pacchetto cresce: alzare qui).
const int _maxBytes = 10 * 1024 * 1024;

abstract class PrivateSource {
  Future<bool> isMember(String uid);
  Future<List<int>> download(String file);
}

class FirebasePrivateSource implements PrivateSource {
  @override
  Future<bool> isMember(String uid) async =>
      (await FirebaseFirestore.instance.collection('groupMembers').doc(uid).get()).exists;

  @override
  Future<List<int>> download(String file) async {
    final data = await FirebaseStorage.instance.ref('$privateStorageFolder$file').getData(_maxBytes);
    if (data == null) throw StateError('file vuoto: $file');
    return data;
  }
}

/// Toglie dal dispositivo i pacchetti privati; il prossimo accesso li riscarica subito
/// (ultimo controllo azzerato). Restituisce quanti ne ha tolti.
Future<int> forgetPrivatePacks(PackStore store) async {
  var removed = 0;
  for (final n in await store.names()) {
    if (!n.startsWith(privatePackPrefix)) continue;
    await store.remove(n);
    removed++;
  }
  if (removed > 0) await store.setLastCheck(DateTime.fromMillisecondsSinceEpoch(0), scope: 'privato');
  return removed;
}

class PrivatePackSync {
  PrivatePackSync({required this.store, required this.source, this.knownIds = const {}});

  final PackStore store;
  final PrivateSource source;

  /// ID delle voci pubbliche (SRD) che le voci private possono citare.
  final Set<String> knownIds;

  Future<UpdateResult> check(String uid, {DateTime? now}) async {
    final at = now ?? DateTime.now();
    final last = await store.lastCheck(scope: 'privato');
    if (last != null && at.difference(last) < checkEvery) return UpdateResult.skippedRecently;
    try {
      if (!await source.isMember(uid)) {
        for (final n in await store.names()) {
          if (n.startsWith(privatePackPrefix)) await store.remove(n);
        }
        await store.setLastCheck(at, scope: 'privato');
        return UpdateResult.upToDate;
      }
      final manifest = jsonDecode(utf8.decode(await source.download('manifest.json'))) as Map;
      await store.setLastCheck(at, scope: 'privato');
      final fresh = <String, (String, CompendiumPack)>{};
      for (final MapEntry(:key, :value) in (manifest['packs'] as Map).entries) {
        final info = value as Map;
        final name = '$privatePackPrefix$key';
        final saved = await store.read(name);
        final current = saved == null ? 0 : (jsonDecode(saved) as Map)['version'] as int;
        if ((info['version'] as int) <= current) continue;
        final bytes = await source.download('${info['file']}');
        if (sha256.convert(bytes).toString() != info['sha256']) continue;
        final text = utf8.decode(bytes);
        final pack = CompendiumPack.fromJson(jsonDecode(text) as Map<String, Object?>);
        if (pack.source == EntrySource.privato) fresh[name] = (text, pack);
      }
      // Tutte le voci che si possono citare: SRD + private nuove + private già salvate.
      final known = {...knownIds, for (final (_, p) in fresh.values) ...p.entries.map((e) => e.id)};
      for (final n in await store.names()) {
        if (!n.startsWith(privatePackPrefix) || isPrivateFileKey(n) || fresh.containsKey(n)) continue;
        try {
          final saved = CompendiumPack.fromJson(jsonDecode((await store.read(n)) ?? '') as Map<String, Object?>);
          known.addAll(saved.entries.map((e) => e.id));
        } catch (_) {} // copia rovinata: si ignora
      }
      var updated = false;
      for (final MapEntry(key: name, value: (text, pack)) in fresh.entries) {
        if (validatePack(pack, public: false, knownIds: known).isNotEmpty) continue;
        await store.write(name, text);
        updated = true;
      }
      // File privati (29/12/2026): icone e mappe, con la loro impronta (private_files.dart).
      if (manifest['files'] case final Map files) {
        if (await syncPrivateFiles(store, files, source.download)) updated = true;
      }
      return updated ? UpdateResult.updated : UpdateResult.upToDate;
    } catch (_) {
      return UpdateResult.failed; // rete o permessi: si riprova domani, resta il vecchio
    }
  }
}
