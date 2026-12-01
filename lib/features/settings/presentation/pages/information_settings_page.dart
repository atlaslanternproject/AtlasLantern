// Sottopagina Impostazioni > Informazioni.
// Oggi mostra le righe esistenti (Versione, Crediti, Licenze: AboutModule).
// Nel sotto-passo 3 diventa come AmaterasuTrip: versione con le Novità, crediti,
// licenze, Segnala un problema / Suggerisci un'idea.
import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../widgets/about/about_module.dart';
import '../widgets/settings_subpage.dart';

class InformationSettingsPage extends StatelessWidget {
  const InformationSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SettingsSubpage(
      title: l10n.settingsInformation,
      subtitle: l10n.settingsInformationSubtitle,
      children: const [AboutModule()],
    );
  }
}
