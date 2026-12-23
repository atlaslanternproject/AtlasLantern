// COMPENDIO — pacchetto PRIVATO (contenuti fuori SRD, Questionario 9, 08/12/2026).
// - Solo dopo l'accesso e solo per chi è nella lista del gruppo (groupMembers/{uid},
//   regole Firestore/Storage): mai negli asset, mai nel repository, mai su Hosting.
// - Al massimo un controllo al giorno: 1 lettura Firestore (sono nella lista?) +
//   il manifest su Storage + i pacchetti davvero più nuovi (impronta sha256 e
//   controlli come i pubblici). Se qualcosa va storto resta quello di prima.
// - Chi esce dalla lista perde anche la copia sul dispositivo.
// - Ospite (nessun accesso, 22/12/2026): forgetPrivatePacks cancella la copia rimasta
//   (uscita interrotta, sessione scaduta) prima di caricare il compendio.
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
  PrivatePackSync({required this.store, required this.source});

  final PackStore store;
  final PrivateSource source;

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
      var updated = false;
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
        if (pack.source != EntrySource.privato || validatePack(pack, public: false).isNotEmpty) continue;
        await store.write(name, text);
        updated = true;
      }
      return updated ? UpdateResult.updated : UpdateResult.upToDate;
    } catch (_) {
      return UpdateResult.failed; // rete o permessi: si riprova domani, resta il vecchio
    }
  }
}
