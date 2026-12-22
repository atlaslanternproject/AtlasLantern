// App Check (ok del proprietario del 07/12/2026): Firebase accetta solo richieste che
// arrivano dalla NOSTRA app (sito o app Android), non da script copiati altrove.
// - Sito: reCAPTCHA Enterprise, invisibile (nessun "non sono un robot"). Quota: 10.000
//   controlli al mese gratis, poi 8 $ fissi fino a 100.000 (docs/audit/COSTI.md).
// - Android: Play Integrity (funziona per l'app installata dal Play Store; nelle prove
//   dal computer si usa il "debug provider").
// ACCESO dal 07/12/2026 (sito registrato in console). La chiave del sito qui sotto è
// pubblica: sta nel sito, non è un segreto.
// IMPORTANTE: l'"applicazione obbligatoria" (enforcement) si accende in console SOLO
// dopo aver visto nelle metriche che quasi tutte le richieste sono verificate:
// accenderla prima bloccherebbe l'app a tutti.
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart';
import '../config/feature_flags.dart';

/// Chiave del sito reCAPTCHA Enterprise (console Firebase > App Check > app web).
/// Vuota = App Check spento sul sito. Registrata dal proprietario il 07/12/2026
/// (token valido 1 ora). Se cambia in console, cambiarla qui.
const String appCheckWebSiteKey = '6LdHp0EuAAAAAGtUAAcV_1YeoguyFkeY8_7y1Qj1';

/// Da chiamare in main.dart subito dopo Firebase.initializeApp. Non blocca mai l'avvio.
Future<void> startAppCheck() async {
  if (!FeatureFlags.appCheckEnabled) return;
  final android = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  if (kIsWeb && appCheckWebSiteKey.isEmpty) return;
  if (!kIsWeb && !android) return; // Windows e iPhone: non ancora (rimandati)
  // Android: si accende quando l'app è registrata in App Check con Play Integrity
  // (serve il collegamento a Play Console). Fino ad allora solo il sito.
  if (android && !FeatureFlags.appCheckAndroidRegistered) return;
  try {
    await FirebaseAppCheck.instance.activate(
      providerWeb: kIsWeb ? ReCaptchaEnterpriseProvider(appCheckWebSiteKey) : null,
      providerAndroid:
          kDebugMode ? const AndroidDebugProvider() : const AndroidPlayIntegrityProvider(),
    );
  } catch (e) {
    debugPrint('App Check non attivato: ${e.runtimeType}');
  }
}
