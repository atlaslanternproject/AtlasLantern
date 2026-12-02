// Messaggio a schermo per ogni problema dell'username (un solo posto per tutte le pagine).
// Testi nei file di traduzione (username…); i limiti vengono da UsernameRules.
import '../../../l10n/app_localizations.dart';
import '../domain/username_rules.dart';

String usernameErrorText(AppLocalizations l10n, UsernameError error) {
  return switch (error) {
    UsernameError.tooShort => l10n.usernameTooShort(UsernameRules.minLength),
    UsernameError.tooLong => l10n.usernameTooLong(UsernameRules.maxLength),
    UsernameError.invalidCharacters => l10n.usernameInvalidChars,
    UsernameError.alreadyTaken => l10n.usernameTaken,
    UsernameError.alreadyHasUsername => l10n.usernameAlreadyHas,
    UsernameError.notSignedIn => l10n.usernameNotSignedIn,
  };
}
