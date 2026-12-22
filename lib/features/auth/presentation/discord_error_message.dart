// Messaggio (perché + cosa fare) per i codici d'errore del ritorno da Discord.
// I codici "functions/…" sono quelli scritti dal server (functions/src/discord.js).
import 'package:flutter/widgets.dart';
import '../../../core/l10n/l10n_extension.dart';

String discordErrorMessage(BuildContext context, String code) {
  final l10n = context.l10n;
  return switch (code) {
    'discord/access_denied' => l10n.discordErrCancelled,
    'discord/state-mismatch' => l10n.discordErrInvalidReturn,
    'functions/already-other-profile' => l10n.accountErrOtherProfile,
    'functions/email-belongs-to-other' => l10n.discordErrEmailTaken,
    'functions/last-method' => l10n.accountMethodLast,
    _ => l10n.accountErrGeneric,
  };
}
