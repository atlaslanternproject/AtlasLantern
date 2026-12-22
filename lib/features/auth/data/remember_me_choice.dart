// "Rimani connesso": UNICO punto in cui si salva la scelta, uguale per TUTTI i metodi
// (email, Google, Discord, registrazione), da chiamare PRIMA di accedere (04/12/2026).
// - sul dispositivo si ricorda la scelta (RememberMeStorage): nell'app, all'avvio,
//   chi non l'aveva scelta esce (remember_me_startup.dart);
// - sul sito si dice anche a Firebase quanto tenere l'accesso: "local" = resta anche
//   chiudendo il browser; "session" = finisce chiudendo la scheda. Così vale anche
//   quando il browser ritrova l'accesso dopo un attimo (prima Google sfuggiva al controllo).
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../../core/storage/remember_me_storage.dart';

Future<void> saveRememberMeChoice(bool remember, {FirebaseAuth? auth}) async {
  await RememberMeStorage.save(remember);
  if (kIsWeb) {
    await (auth ?? FirebaseAuth.instance)
        .setPersistence(remember ? Persistence.LOCAL : Persistence.SESSION);
  }
}
