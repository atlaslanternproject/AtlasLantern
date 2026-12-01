// Interruttori delle funzioni pronte nel codice ma in attesa di un ok del proprietario.
// Finché sono false, la voce si vede come "Funzionalità in arrivo" (niente di rotto
// sul sito). Per attivarne una: metterla a true SOLO dopo l'ok indicato, poi
// controlli → versione → commit → pubblicazione (regola di CLAUDE.md).
class FeatureFlags {
  const FeatureFlags._();

  /// Informativa privacy: testo in bozza (docs/decisioni/INFORMATIVA-PRIVACY-BOZZA.md).
  /// true dopo l'ok del proprietario sul testo.
  static const bool privacyPolicyApproved = false;

  /// Cambio username ed eliminazione account: servono le regole Firestore nuove (S13).
  /// true dopo l'ok del proprietario E la pubblicazione delle regole.
  static const bool accountRulesPublished = false;

  /// Ritratto del profilo: serve Cloud Storage attivo + regole di Storage pubblicate.
  /// true dopo l'attivazione in console E la pubblicazione delle regole.
  static const bool profilePhotoEnabled = false;
}
