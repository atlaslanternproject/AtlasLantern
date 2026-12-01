// Messaggio a schermo per ogni problema dell'username (un solo posto per tutte le pagine).
// TODO localizzazione: questi testi vanno spostati nei file .arb (tappa Localizzazione).
import '../domain/username_rules.dart';

String usernameErrorText(UsernameError error) {
  return switch (error) {
    UsernameError.tooShort =>
      'L\'username deve avere almeno ${UsernameRules.minLength} caratteri.',
    UsernameError.tooLong =>
      'L\'username può avere al massimo ${UsernameRules.maxLength} caratteri.',
    UsernameError.invalidCharacters =>
      'Usa solo lettere senza accenti, numeri e trattino basso (_).',
    UsernameError.alreadyTaken =>
      'Questo username è già in uso. Scegline un altro.',
    UsernameError.alreadyHasUsername =>
      'Hai già un username.',
    UsernameError.notSignedIn =>
      'Accesso non trovato. Esci e rientra.',
  };
}
