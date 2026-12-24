// PULIZIA DEL DISPOSITIVO all'uscita e all'eliminazione dell'account (prove del 09/12/2026):
// chi entra dopo con un altro account parte pulito. Si cancellano TUTTI i dati salvati
// dall'app sul dispositivo (preferenze, aperti di recente, preferiti, traguardi, storico dei
// tiri, "Rimani connesso", Novità viste, pacchetti del compendio scaricati) e le immagini
// tenute in memoria. Le scelte salvate sull'account tornano al prossimo accesso.
// Eccezioni: le revisioni del compendio ancora da riportare (solo modalità
// sviluppatore, strumento del proprietario, nessun dato personale): si perderebbero per
// sempre. Per cancellare anche quelle: togliere la riga da [keepOnWipe]. E (F5.2) il segno
// "copia di Firestore da svuotare alla prossima apertura" (core/firebase/firestore_offline.dart).
import 'package:flutter/painting.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../compendium/data/review_store.dart';
import '../firebase/firestore_offline.dart';
import '../../features/auth/data/deletion_marker.dart';
import '../../features/mascot/provider/mascot_provider.dart' show mascotStorageKey;

/// Chiavi che restano (vedi sopra). Se si aggiunge una chiave qui: spiegare perché.
/// F5.2: [cacheClearPendingKey] resta perché dice all'app di riprovare a svuotare la
/// copia di Firestore alla prossima apertura (non è un dato personale).
/// 22/12/2026: [deletionPendingKey] resta perché, se l'eliminazione dell'account si è
/// fermata a metà, al rientro l'app propone di finirla (solo il codice dell'account).
/// 24/12/2026: [mascotStorageKey] resta perché ricorda quali account hanno già visto la
/// guida di Lucien (solo uid, mai email) e le guide delle pagine già viste: senza, la guida
/// tornava a ogni nuovo accesso (decisione del proprietario: solo al primo accesso).
const Set<String> keepOnWipe = {reviewStoreKey, cacheClearPendingKey, deletionPendingKey, mascotStorageKey};

Future<void> wipeDeviceData() async {
  final prefs = await SharedPreferences.getInstance();
  for (final k in prefs.getKeys().toList()) {
    if (!keepOnWipe.contains(k)) await prefs.remove(k);
  }
  PaintingBinding.instance.imageCache
    ..clear()
    ..clearLiveImages();
}
