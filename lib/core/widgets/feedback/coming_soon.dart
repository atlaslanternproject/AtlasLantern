// "Funzionalità in arrivo": UNICO modo di segnalare una voce visibile ma non
// ancora pronta (decisione del 01/12/2026). Al tocco mostra un messaggio in basso.
// Usato da AtlasSettingsCard (comingSoon) e dal pulsante Discord.
// Per cambiare il testo: commonComingSoon in lib/l10n/app_*.arb.
import 'package:flutter/material.dart';
import '../../l10n/l10n_extension.dart';

/// [message]: testo specifico (es. "arriverà con le campagne"); se manca,
/// quello generico.
void showComingSoon(BuildContext context, {String? message}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(message ?? context.l10n.commonComingSoon)),
    );
}
