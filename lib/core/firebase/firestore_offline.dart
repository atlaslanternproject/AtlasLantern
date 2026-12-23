// FIRESTORE SENZA CONNESSIONE (F5.2, 22/12/2026, strada A scelta dal proprietario).
// - Copia dei dati SUL DISPOSITIVO anche sul sito (IndexedDB del browser): le modifiche
//   fatte senza rete restano anche chiudendo la pagina e partono da sole al ritorno della
//   connessione. Su Android la copia c'era già.
// - Sito aperto in PIÙ SCHEDE: le schede condividono la stessa copia
//   (WebPersistentMultipleTabManager); senza, la seconda scheda darebbe errore.
// - All'uscita: [FirestoreLocalCache.hasUnsyncedWrites] dice se ci sono modifiche non
//   ancora online (per l'avviso) e [FirestoreLocalCache.clear] svuota la copia, così un
//   altro account sullo stesso dispositivo non trova niente del primo. Se non riesce
//   (altre schede aperte) si riprova da soli alla prossima apertura, prima di ogni lettura.
// Da chiamare in main.dart SUBITO dopo Firebase.initializeApp, prima di ogni lettura.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../update/remote_version.dart';

/// Impostazioni della copia sul dispositivo (anche per i test).
Settings firestoreOfflineSettings({required bool web}) => Settings(
      persistenceEnabled: true,
      webPersistentTabManager: web ? const WebPersistentMultipleTabManager() : null,
    );

void enableFirestoreOffline(FirebaseFirestore db) {
  db.settings = firestoreOfflineSettings(web: kIsWeb);
}

/// Quanto aspettare il server prima di dire "ci sono modifiche non ancora online"
/// (se l'avviso compare troppo spesso con una rete lenta: alzare qui).
const Duration unsyncedWait = Duration(seconds: 3);

class FirestoreLocalCache {
  const FirestoreLocalCache(this._db);

  final FirebaseFirestore _db;

  /// true se ci sono modifiche che il server non ha ancora ricevuto.
  Future<bool> hasUnsyncedWrites() async {
    try {
      await _db.waitForPendingWrites().timeout(unsyncedWait);
      return false;
    } catch (_) {
      return true; // senza risposta entro [unsyncedWait]: meglio avvisare
    }
  }

  /// Svuota la copia sul dispositivo. Sul sito poi la pagina si ricarica: dopo lo
  /// svuotamento Firestore non si può più usare finché non riparte.
  /// Se non riesce (es. il sito è aperto in un'altra scheda) lo segna e si riprova
  /// alla prossima apertura ([retryPendingCacheClear]).
  Future<void> clear() async {
    await clearOrMarkPending(() async {
      await _db.terminate();
      await _db.clearPersistence();
    });
    if (kIsWeb) reloadPage();
  }
}

/// Segno sul dispositivo: "l'ultima pulizia della copia non è riuscita" (resta anche
/// dopo la pulizia del dispositivo: core/storage/device_wipe.dart).
const String cacheClearPendingKey = 'firestore.cacheClearPending';

/// Tempo massimo per una pulizia all'apertura (poi si riprova la volta dopo).
const Duration cacheClearTimeout = Duration(seconds: 5);

/// Prova [clear]; se non riesce mette il segno, se riesce lo toglie. true = riuscita.
Future<bool> clearOrMarkPending(Future<void> Function() clear) async {
  final prefs = await SharedPreferences.getInstance();
  try {
    await clear().timeout(cacheClearTimeout);
    await prefs.remove(cacheClearPendingKey);
    return true;
  } catch (e) {
    // La copia resta, ma l'app legge solo i dati dell'account entrato (percorsi con il
    // suo uid, regole sul server). Si riprova alla prossima apertura.
    debugPrint('Copia locale non svuotata: ${e.runtimeType}');
    await prefs.setBool(cacheClearPendingKey, true);
    return false;
  }
}

/// All'apertura dell'app, PRIMA di ogni lettura: se l'ultima pulizia non era riuscita,
/// riprova. Se non riesce ancora (altre schede ancora aperte) l'app parte lo stesso.
Future<void> retryPendingCacheClear(Future<void> Function() clear) async {
  final prefs = await SharedPreferences.getInstance();
  if (prefs.getBool(cacheClearPendingKey) != true) return;
  await clearOrMarkPending(clear);
}
