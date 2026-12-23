// ELIMINAZIONE DELL'ACCOUNT — l'ordine dei passi (F5.2, 22/12/2026, richiesta del proprietario).
// 1. Connessione: senza rete NON si parte (niente cancellazioni a metà rimaste in coda).
// 2. Conferma dell'accesso (password o Google): prima di toccare qualsiasi dato.
// 3. Personaggi. 4. Altri dati (ritratto). 5. Profilo + username. 6. Account (per ultimo).
// 7. Uscita e pulizia del dispositivo.
// Ogni passo si può ripetere senza danni (se non trova niente da cancellare, va avanti):
// se qualcosa si interrompe, l'account esiste ancora (si cancella per ultimo), quindi
// l'utente rientra e riprova da capo. Solo Dart puro: i passi veri li dà auth_controller.dart.

/// Senza connessione: l'eliminazione non parte (non è stato cancellato niente).
class AccountOfflineException implements Exception {
  const AccountOfflineException();
}

typedef DeletionStep = Future<void> Function();

class AccountDeletionSteps {
  const AccountDeletionSteps({
    required this.checkOnline,
    required this.reauthenticate,
    required this.deleteCharacters,
    required this.deleteExtraData,
    required this.deleteProfile,
    required this.deleteUser,
    required this.signOut,
  });

  final DeletionStep checkOnline;
  final DeletionStep reauthenticate;
  final DeletionStep deleteCharacters;
  final DeletionStep deleteExtraData;
  final DeletionStep deleteProfile;
  final DeletionStep deleteUser;
  final DeletionStep signOut;

  /// I passi nell'ordine giusto (se va cambiato l'ordine: qui).
  List<DeletionStep> get ordered =>
      [checkOnline, reauthenticate, deleteCharacters, deleteExtraData, deleteProfile, deleteUser, signOut];
}

/// Esegue i passi uno dopo l'altro; al primo errore si ferma e lo rilancia.
Future<void> runAccountDeletion(AccountDeletionSteps steps) async {
  for (final step in steps.ordered) {
    await step();
  }
}
