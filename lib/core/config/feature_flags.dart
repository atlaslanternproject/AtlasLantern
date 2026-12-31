// Interruttori delle funzioni pronte nel codice ma in attesa di un ok del proprietario.
// Finché sono false, la voce si vede come "Funzionalità in arrivo" (niente di rotto
// sul sito). Per attivarne una: metterla a true SOLO dopo l'ok indicato, poi
// controlli → versione → commit → pubblicazione (regola di CLAUDE.md).
class FeatureFlags {
  const FeatureFlags._();

  /// Informativa privacy: testo in bozza (docs/decisioni/INFORMATIVA-PRIVACY-BOZZA.md).
  /// true dopo l'ok del proprietario sul testo.
  static const bool privacyPolicyApproved = true; // approvata il 02/12/2026

  /// Cambio username ed eliminazione account: servono le regole Firestore nuove (S13).
  /// true dopo l'ok del proprietario E la pubblicazione delle regole.
  static const bool accountRulesPublished = true; // regole S13 pubblicate il 02/12/2026

  /// Ritratto del profilo: serve Cloud Storage attivo + regole di Storage pubblicate.
  /// true dopo l'attivazione in console E la pubblicazione delle regole.
  static const bool profilePhotoEnabled = true; // Storage attivo (europe-west1) e regole pubblicate il 02/12/2026

  /// Funzioni sul server (functions/): Discord, "Esci da tutti i dispositivi",
  /// controllo della modalità sviluppatore. true dopo l'ok del proprietario E
  /// `firebase deploy --only functions`. Finché è false: voci "in arrivo".
  static const bool serverFunctionsPublished = true; // pubblicate il 04/12/2026 (ok del proprietario)

  /// Regole Firestore V2 (firestore.rules, prove 41-54 sull'emulatore): bio del
  /// profilo, email allineata, impostazioni salvate sull'account.
  /// true dopo l'ok del proprietario E `firebase deploy --only firestore:rules`.
  static const bool accountRulesV2Published = true; // pubblicate il 04/12/2026 dopo l'emulatore (59/59)

  /// Termini d'uso: bozza da approvare (docs/decisioni/TERMINI-BOZZA.md, testo
  /// in termsBody). true dopo l'ok del proprietario sul testo.
  static const bool termsApproved = false;

  /// App Check (ok del proprietario del 07/12/2026, core/firebase/app_check_startup.dart).
  /// true quando il sito è registrato in console e c'è la chiave del sito.
  static const bool appCheckEnabled = true; // sito registrato il 07/12/2026; enforcement ancora spento

  /// App Check su Android (Play Integrity): true dopo la registrazione in console.
  static const bool appCheckAndroidRegistered = false;

  /// Lista del gruppo e pacchetto privato del compendio (Questionario 9, 08/12/2026):
  /// true SOLO dopo l'ok del proprietario e la pubblicazione di regole Firestore e
  /// Storage + funzione groupMembers (docs/decisioni/DA-CONFERMARE.md n. 10).
  /// 29/12/2026 (Pubblicazione C): regole Storage e funzioni pubblicate, file caricati → acceso.
  /// Se qualcosa di privato si vede da ospite: rimettere false e ripubblicare il sito.
  static const bool groupListPublished = true;

  /// Personaggi (F5.2, 22/12/2026): regole Firestore di players/{uid}/characters.
  /// true SOLO dopo l'ok del proprietario E `firebase deploy --only firestore:rules`.
  /// Finché è false: l'esportazione e l'eliminazione dell'account non leggono i
  /// personaggi (con le regole vecchie verrebbero rifiutate e bloccherebbero tutto).
  static const bool characterRulesPublished = true; // regole F5.2 pubblicate il 22/12/2026 (emulatore 99/99)

  /// Ritratto dei personaggi (30/12/2026): un'immagine per personaggio in users/{uid}/characters.
  /// Vale solo con il blocco "Ritratto di un personaggio" di storage.rules pubblicato.
  /// Con false: "Carica un ritratto" dice "in arrivo" e nessuno chiama Storage.
  static const bool characterPortraitsEnabled = true; // ok del proprietario e regole Storage pubblicate il 30/12/2026

  /// Creazione guidata per tutti (30/12/2026). Spento = "Nuovo personaggio" apre il modulo breve e
  /// la guidata si vede solo in Modalità sviluppatore. Acceso = "Nuovo personaggio" apre "Crea
  /// personaggio" per tutti e il modulo breve resta solo per "Modifica".
  /// Lo legge creation_open_provider.dart.
  static const bool guidedCreationForAll = true; // ok del proprietario del 30/12/2026

  /// Stato di gioco della scheda (31/12/2026): punti ferita, slot, usi, condizioni, morte e riposi
  /// completi. Servono le regole Firestore nuove (play.state): con quelle vecchie il server
  /// rifiuterebbe il salvataggio. true SOLO dopo l'ok del proprietario E la pubblicazione delle regole.
  /// Lo legge game_state_provider.dart. Con false la scheda resta com'era.
  static const bool gameStatePublished = false;
}
