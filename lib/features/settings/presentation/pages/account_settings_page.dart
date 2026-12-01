// Sottopagina Impostazioni > Account (come AmaterasuTrip): Email, Password,
// Account collegati, Sessione, Elimina account.
// Oggi tutte "in arrivo": Email, Password, Account collegati e Sessione nel
// sotto-passo 6; Elimina account nel sotto-passo 7 (regole nuove, S13).
import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/widgets/settings/atlas_settings_card.dart';
import '../widgets/settings_subpage.dart';

class AccountSettingsPage extends StatelessWidget {
  const AccountSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SettingsSubpage(
      title: l10n.settingsAccount,
      subtitle: l10n.settingsAccountSubtitle,
      children: [
        AtlasSettingsCard(
          icon: Icons.alternate_email,
          title: l10n.accountEmail,
          subtitle: l10n.accountEmailSubtitle,
          comingSoon: true,
        ),
        AtlasSettingsCard(
          icon: Icons.key_outlined,
          title: l10n.accountPassword,
          subtitle: l10n.accountPasswordSubtitle,
          comingSoon: true,
        ),
        AtlasSettingsCard(
          icon: Icons.link,
          title: l10n.accountLinkedAccounts,
          subtitle: l10n.accountLinkedAccountsSubtitle,
          comingSoon: true,
        ),
        AtlasSettingsCard(
          icon: Icons.devices_outlined,
          title: l10n.accountSession,
          subtitle: l10n.accountSessionSubtitle,
          comingSoon: true,
        ),
        AtlasSettingsCard(
          icon: Icons.delete_outline,
          title: l10n.accountDelete,
          subtitle: l10n.accountDeleteSubtitle,
          comingSoon: true,
        ),
      ],
    );
  }
}
