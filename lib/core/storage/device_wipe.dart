// PULIZIA DEL DISPOSITIVO all'uscita e all'eliminazione dell'account (prove del 09/12/2026):
// chi entra dopo con un altro account parte pulito. Si cancellano TUTTI i dati salvati
// dall'app sul dispositivo (preferenze, aperti di recente, preferiti, traguardi, storico dei
// tiri, "Rimani connesso", Novità viste, pacchetti del compendio scaricati) e le immagini
// tenute in memoria. Le scelte salvate sull'account tornano al prossimo accesso.
// Unica eccezione: le revisioni del compendio ancora da riportare (solo modalità
// sviluppatore, strumento del proprietario, nessun dato personale): si perderebbero per
// sempre. Per cancellare anche quelle: togliere la riga da [keepOnWipe].
import 'package:flutter/painting.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../compendium/data/review_store.dart';

/// Chiavi che restano (vedi sopra). Se si aggiunge una chiave qui: spiegare perché.
const Set<String> keepOnWipe = {reviewStoreKey};

Future<void> wipeDeviceData() async {
  final prefs = await SharedPreferences.getInstance();
  for (final k in prefs.getKeys().toList()) {
    if (!keepOnWipe.contains(k)) await prefs.remove(k);
  }
  PaintingBinding.instance.imageCache
    ..clear()
    ..clearLiveImages();
}
