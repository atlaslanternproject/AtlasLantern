// Con quali metodi l'utente può accedere (come AccountProviderAccess di AmaterasuTrip):
// serve a mostrare le opzioni giuste in Account (es. cambio password solo se
// l'account ha una password; per chi entra solo con Google, un avviso).
// Lavora su un elenco di codici (providerId) per poterlo testare senza Firebase.

const String passwordProviderId = 'password';
const String googleProviderId = 'google.com';

/// Discord non è un metodo di Firebase: lo collega la funzione sul server
/// (functions/). Finché non è pubblicata resta "in arrivo".
const String discordMethodId = 'discord';

bool hasPasswordAccess(Iterable<String> providerIds) =>
    providerIds.contains(passwordProviderId);

bool hasGoogleAccess(Iterable<String> providerIds) =>
    providerIds.contains(googleProviderId);

/// Esito del cambio password, per scegliere il messaggio a schermo.
enum PasswordChangeError {
  wrongCurrent,
  weak,
  mismatch,
  tooManyRequests,
  other,
}

/// Controllo prima di chiamare Firebase: nuova password uguale alla conferma.
PasswordChangeError? checkNewPassword(String newPassword, String confirm) {
  if (newPassword != confirm) return PasswordChangeError.mismatch;
  if (newPassword.length < 6) return PasswordChangeError.weak;
  return null;
}

/// Codice d'errore di Firebase → esito per l'utente.
PasswordChangeError passwordErrorFromCode(String code) {
  return switch (code) {
    'wrong-password' || 'invalid-credential' => PasswordChangeError.wrongCurrent,
    'weak-password' => PasswordChangeError.weak,
    'too-many-requests' => PasswordChangeError.tooManyRequests,
    _ => PasswordChangeError.other,
  };
}

/// Si può togliere un metodo solo se ne resta almeno un altro (03/12/2026).
bool canRemoveMethod(Iterable<String> providerIds) => providerIds.length > 1;

/// Esito di cambio email e aggiunta/rimozione dei metodi di accesso.
enum AccountMethodError {
  /// Il metodo (o l'email) appartiene già a un altro profilo Atlas.
  otherProfile,
  wrongPassword,
  weakPassword,
  invalidEmail,
  sameEmail,
  recentLogin,
  popupBlocked,
  tooManyRequests,
  other,
}

/// Codice d'errore di Firebase → esito per l'utente.
AccountMethodError accountMethodErrorFromCode(String code) {
  return switch (code) {
    'credential-already-in-use' ||
    'email-already-in-use' ||
    'account-exists-with-different-credential' ||
    'provider-already-linked' =>
      AccountMethodError.otherProfile,
    'wrong-password' || 'invalid-credential' => AccountMethodError.wrongPassword,
    'weak-password' => AccountMethodError.weakPassword,
    'invalid-email' || 'missing-email' => AccountMethodError.invalidEmail,
    'requires-recent-login' => AccountMethodError.recentLogin,
    'popup-blocked' => AccountMethodError.popupBlocked,
    'too-many-requests' => AccountMethodError.tooManyRequests,
    _ => AccountMethodError.other,
  };
}

/// Controllo prima di chiamare Firebase per il cambio email.
AccountMethodError? checkNewEmail(String newEmail, String? currentEmail) {
  final e = newEmail.trim().toLowerCase();
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(e)) {
    return AccountMethodError.invalidEmail;
  }
  if (e == (currentEmail ?? '').toLowerCase()) return AccountMethodError.sameEmail;
  return null;
}
