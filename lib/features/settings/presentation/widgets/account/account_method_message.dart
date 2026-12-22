// Messaggio per l'utente (perché + cosa fare) per ogni esito di cambio email e
// metodi di accesso. Usato con AtlasErrorBox, che mostra anche il codice tecnico.
import 'package:flutter/widgets.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../domain/account_access.dart';

String accountMethodMessage(BuildContext context, AccountMethodError error) {
  final l10n = context.l10n;
  return switch (error) {
    AccountMethodError.otherProfile => l10n.accountErrOtherProfile,
    AccountMethodError.wrongPassword => l10n.accountPasswordWrong,
    AccountMethodError.weakPassword => l10n.accountPasswordWeak,
    AccountMethodError.invalidEmail => l10n.accountErrInvalidEmail,
    AccountMethodError.sameEmail => l10n.accountErrSameEmail,
    AccountMethodError.recentLogin => l10n.accountErrRecentLogin,
    AccountMethodError.popupBlocked => l10n.accountErrPopupBlocked,
    AccountMethodError.tooManyRequests => l10n.accountPasswordTooMany,
    AccountMethodError.other => l10n.accountErrGeneric,
  };
}
