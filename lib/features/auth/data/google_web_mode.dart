// Accesso con Google SUL SITO (correzione del 02/12/2026):
// - telefono (Android/iPhone nel browser) → REINDIRIZZAMENTO alla pagina di Google
//   e ritorno al sito: le finestre popup sui telefoni sono fragili;
// - computer → finestra POPUP (come prima, funziona).
// Dominio di accesso (authDomain): sul telefono si usa lo STESSO dominio del sito
// (atlaslantern.web.app). Con un dominio diverso (…firebaseapp.com) i browser recenti
// (Safari, Chrome, Firefox) bloccano i dati tra domini e il ritorno da Google si perde.
// Serve che in Google Cloud il client OAuth abbia l'indirizzo
// https://atlaslantern.web.app/__/auth/handler (passi in docs/PROGRESS.md).
// Se si aggiunge un altro dominio del sito: metterlo in [siteAuthHosts].
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Domini del sito che fanno anche da dominio di accesso (Firebase Hosting
/// risponde da solo a /__/auth/handler su questi indirizzi).
const Set<String> siteAuthHosts = {'atlaslantern.web.app'};

/// Chiave (sul dispositivo) che ricorda "partito verso Google, si aspetta il ritorno".
const String googleRedirectPendingKey = 'google_redirect_pending';

/// true sul sito aperto da telefono: si usa il reindirizzamento.
bool get googleUsesRedirect =>
    kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

/// Opzioni di Firebase con il dominio di accesso giusto: sul sito da telefono
/// il dominio del sito stesso; altrove quelle di sempre.
FirebaseOptions withSiteAuthDomain(FirebaseOptions options) {
  if (!googleUsesRedirect) return options;
  final host = Uri.base.host;
  if (!siteAuthHosts.contains(host)) return options;
  return options.copyWith(authDomain: host);
}
