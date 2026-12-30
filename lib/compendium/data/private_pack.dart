// COMPENDIO — pacchetto PRIVATO (contenuti fuori SRD, Questionario 9, 08/12/2026).
// - Solo dopo l'accesso e solo per chi è nella lista del gruppo (groupMembers/{uid},
//   regole Firestore/Storage): mai negli asset, mai nel repository, mai su Hosting.
// - Al massimo un controllo RIUSCITO al giorno: 1 lettura Firestore (sono nella lista?) +
//   il manifest su Storage + i pacchetti davvero più nuovi (impronta sha256 e
//   controlli come i pubblici). Se qualcosa va storto resta quello di prima.
// - 30/12/2026 (contenuti che comparivano solo dopo più ricariche):
//   · chi NON è in lista si ricontrolla a ogni apertura (una lettura Firestore per apertura);
//   · l'ora del controllo si salva solo con i pacchetti scritti, controllati e completi: un
//     pacchetto scartato (impronta, controlli, scrittura) = controllo non riuscito, si riprova;
//     se uno non va, non se ne scrive nessuno (restano tutti quelli di prima);
//   · i file (icone, mappe) che mancano si riprovano all'apertura dopo;
//   · esito con il motivo, l'ora e le voci (private_sync_status.dart), mai nascosto;
//   · [force] ("Controlla ora", lista del gruppo cambiata) salta il limite di un giorno.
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
import 'private_sync_status.dart';

export 'private_sync_status.dart';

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
  await store.remove(privateStatusKey);
  return removed;
}

class PrivatePackSync {
  PrivatePackSync({required this.store, required this.source, this.knownIds = const {}});

  final PackStore store;
  final PrivateSource source;

  /// ID delle voci pubbliche (SRD) che le voci private possono citare.
  final Set<String> knownIds;

  Future<PrivateSyncStatus> check(String uid, {DateTime? now, bool force = false}) async {
    final at = now ?? DateTime.now();
    final last = await store.lastCheck(scope: 'privato');
    if (!force && last != null && last.millisecondsSinceEpoch > 0 && at.difference(last) < checkEvery) {
      final saved = await readPrivateStatus(store);
      return PrivateSyncStatus(saved.outcome, at: saved.at, entries: saved.entries, skipped: true);
    }
    final status = await _run(uid, at);
    await savePrivateStatus(store, status);
    return status;
  }

  Future<PrivateSyncStatus> _run(String uid, DateTime at) async {
    try {
      if (!await source.isMember(uid)) {
        var removed = false;
        for (final n in await store.names()) {
          if (n.startsWith(privatePackPrefix)) {
            await store.remove(n);
            removed = true;
          }
        }
        // Niente ora salvata: chi viene aggiunto alla lista scarica alla prossima apertura.
        return PrivateSyncStatus(PrivateOutcome.notMember, at: at, packsChanged: removed, filesChanged: removed);
      }
      final manifest = jsonDecode(utf8.decode(await source.download('manifest.json'))) as Map;
      final fresh = <String, (String, CompendiumPack)>{};
      for (final MapEntry(:key, :value) in (manifest['packs'] as Map).entries) {
        final info = value as Map;
        final name = '$privatePackPrefix$key';
        if ((info['version'] as int) <= await _savedVersion(name)) continue;
        final bytes = await source.download('${info['file']}');
        if (sha256.convert(bytes).toString() != info['sha256']) throw const PrivateSyncError(PrivateOutcome.badHash);
        final text = utf8.decode(bytes);
        final pack = CompendiumPack.fromJson(jsonDecode(text) as Map<String, Object?>);
        if (pack.source != EntrySource.privato) throw const PrivateSyncError(PrivateOutcome.invalid);
        fresh[name] = (text, pack);
      }
      // Tutte le voci che si possono citare: SRD + private nuove + private già salvate.
      final known = {...knownIds, for (final (_, p) in fresh.values) ...p.entries.map((e) => e.id)};
      for (final n in await store.names()) {
        if (!n.startsWith(privatePackPrefix) || isPrivateFileKey(n) || fresh.containsKey(n)) continue;
        final saved = await _savedPack(n);
        if (saved != null) known.addAll(saved.entries.map((e) => e.id));
      }
      for (final (_, pack) in fresh.values) {
        if (validatePack(pack, public: false, knownIds: known).isNotEmpty) throw const PrivateSyncError(PrivateOutcome.invalid);
      }
      await _writeAll({for (final MapEntry(:key, :value) in fresh.entries) key: value.$1});
      // File privati (29/12/2026): icone e mappe, con la loro impronta (private_files.dart).
      var filesOk = true;
      var filesChanged = false;
      if (manifest['files'] case final Map files) {
        filesChanged = await syncPrivateFiles(store, files, source.download, onMissing: () => filesOk = false);
      }
      // L'ora si salva solo adesso: pacchetti scritti, controllati e completi (e file tutti arrivati).
      if (filesOk) await store.setLastCheck(at, scope: 'privato');
      return PrivateSyncStatus(PrivateOutcome.success, at: at, entries: await _entries(), packsChanged: fresh.isNotEmpty, filesChanged: filesChanged);
    } catch (e) {
      // Resta quello di prima; senza ora salvata si riprova alla prossima apertura.
      return PrivateSyncStatus(classifyPrivateError(e), at: at, entries: await _entries());
    }
  }

  Future<int> _savedVersion(String name) async => (await _savedPack(name))?.version ?? 0;

  Future<CompendiumPack?> _savedPack(String name) async {
    try {
      final s = await store.read(name);
      return s == null ? null : CompendiumPack.fromJson(jsonDecode(s) as Map<String, Object?>);
    } catch (_) {
      return null; // copia rovinata: si ignora (e si riscarica)
    }
  }

  /// Scrive tutti i pacchetti o nessuno: se una scrittura fallisce rimette quelli di prima.
  Future<void> _writeAll(Map<String, String> packs) async {
    final before = {for (final n in packs.keys) n: await store.read(n)};
    try {
      for (final MapEntry(:key, :value) in packs.entries) {
        await store.write(key, value);
      }
    } catch (_) {
      for (final MapEntry(:key, :value) in before.entries) {
        try {
          value == null ? await store.remove(key) : await store.write(key, value);
        } catch (_) {} // si fa il possibile: la copia rovinata si scarta alla lettura
      }
      throw const PrivateSyncError(PrivateOutcome.storageFull);
    }
  }

  /// Voci private sul dispositivo (tutti i pacchetti salvati).
  Future<int> _entries() async {
    var n = 0;
    for (final name in await store.names()) {
      if (!name.startsWith(privatePackPrefix) || isPrivateFileKey(name)) continue;
      n += (await _savedPack(name))?.entries.length ?? 0;
    }
    return n;
  }
}
