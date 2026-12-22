// Versione pubblicata sul sito (Notifiche > "Nuova versione disponibile",
// 03/12/2026). Sul sito legge version.json dal nostro Hosting; su telefono e
// computer non fa nulla (gli aggiornamenti arrivano dallo store).
// Nessun servizio esterno: è un file del nostro sito (costi: docs/audit/COSTI.md).
export 'remote_version_stub.dart'
    if (dart.library.js_interop) 'remote_version_web.dart';
