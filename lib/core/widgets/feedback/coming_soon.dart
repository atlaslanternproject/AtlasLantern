// "Funzionalità in arrivo": UNICO modo di segnalare una voce visibile ma non
// ancora pronta (decisione del 01/12/2026). Al tocco mostra il pop-up comune
// (card al centro con "Ho capito", atlas_popup.dart).
// Usato da AtlasSettingsCard (comingSoon) e dal pulsante Discord.
// Per cambiare il testo: commonComingSoon in lib/l10n/app_*.arb.
import 'package:flutter/material.dart';
import '../icons/atlas_icon.dart';
import '../../l10n/l10n_extension.dart';
import 'atlas_popup.dart';

/// [message]: testo specifico (es. "arriverà con le campagne"); se manca,
/// quello generico.
Future<void> showComingSoon(BuildContext context, {String? message}) {
  return showAtlasMessage(
    context,
    message ?? context.l10n.commonComingSoon,
    iconAsset: AtlasIcons.comingSoon,
  );
}
