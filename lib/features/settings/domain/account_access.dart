// Con quali metodi l'utente può accedere (come AccountProviderAccess di AmaterasuTrip):
// serve a mostrare le opzioni giuste in Account (es. cambio password solo se
// l'account ha una password; per chi entra solo con Google, un avviso).
// Lavora su un elenco di codici (providerId) per poterlo testare senza Firebase.

const String passwordProviderId = 'password';
const String googleProviderId = 'google.com';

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
