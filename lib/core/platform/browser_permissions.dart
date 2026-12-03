// Stato di un permesso del browser (Permessi, 03/12/2026): 'granted', 'denied',
// 'prompt' (da chiedere) o null se non si può sapere (app, o browser che non lo
// dice). Sul sito usa navigator.permissions; altrove restituisce sempre null.
export 'browser_permissions_stub.dart'
    if (dart.library.js_interop) 'browser_permissions_web.dart';
