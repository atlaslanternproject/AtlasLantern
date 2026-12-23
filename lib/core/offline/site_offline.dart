// SITO SENZA CONNESSIONE (tappa-sito-offline, 23/12/2026): quali file dell'app tenere
// pronti sul dispositivo dopo la prima visita. Le copia il service worker (web/atlas_sw.js),
// sempre dalla rete quando c'è: chi ha la rete vede sempre l'ultima versione.
// - Si tengono: Biblioteca SRD (assets/compendium), icone, oggetti, Lucien, caratteri,
//   immagini, Novità: tutto ciò che è dentro l'app, quindi solo contenuti pubblici SRD.
// - NON si tengono pronti (si copiano solo se si usano davvero): i modelli 3D dei dadi
//   (circa 11 MB, servono solo con l'accesso). Per cambiarli: offlineSkip. Il loro visore
//   (circa 1 MB) SI tiene (23/12/2026): senza il suo template.html resterebbe in attesa
//   per sempre; senza rete il dado 3D non compare ma il tiro dà il risultato.
// - Mai niente che si chiami "privato" (il pacchetto privato non è dentro l'app: sta su
//   Storage, un altro indirizzo che il service worker non copia mai).
// Avvio: startSiteOffline() in main.dart (solo sul sito; altrove non fa niente).
export 'site_offline_stub.dart' if (dart.library.js_interop) 'site_offline_web.dart';

/// Inizi dei percorsi degli asset da NON tenere pronti (se servono più file offline: togliere qui).
const List<String> offlineSkip = ['assets/models/dice/'];

/// File di Flutter accanto agli asset, sempre da tenere (elenco e caratteri).
const List<String> offlineFixedUrls = [
  'assets/AssetManifest.bin',
  'assets/AssetManifest.bin.json',
  'assets/FontManifest.json',
  'assets/fonts/MaterialIcons-Regular.otf',
];

/// Asset (chiavi di AssetManifest) da tenere pronti, in ordine.
List<String> offlineAssetKeys(Iterable<String> assets) => [
      for (final a in assets)
        if (!offlineSkip.any(a.startsWith) && !a.toLowerCase().contains('privat')) a,
    ]..sort();
