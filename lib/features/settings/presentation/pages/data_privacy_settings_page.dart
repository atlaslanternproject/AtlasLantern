// Sottopagina Impostazioni > Dati e privacy: Informativa privacy, Permessi
// (permissions_settings_page.dart), Backup ed esportazione, Importa.
// Informativa: pagina pronta (privacy_policy_page.dart), "in arrivo" finché il
// proprietario non approva la bozza (FeatureFlags.privacyPolicyApproved).
// Backup ed Importa restano "in arrivo" (arriveranno con i personaggi).
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/app_routes.dart';
import '../../../../core/config/feature_flags.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/widgets/icons/atlas_icon.dart';
import '../../../../core/widgets/settings/atlas_settings_card.dart';
import '../widgets/settings_subpage.dart';

class DataPrivacySettingsPage extends StatelessWidget {
  const DataPrivacySettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SettingsSubpage(
      title: l10n.settingsDataPrivacy,
      subtitle: l10n.settingsDataPrivacySubtitle,
      children: [
        AtlasSettingsCard(
          icon: Icons.policy_outlined,
          title: l10n.dataPrivacyPolicy,
          subtitle: l10n.dataPrivacyPolicySubtitle,
          // "In arrivo" finché il proprietario non approva il testo.
          comingSoon: !FeatureFlags.privacyPolicyApproved,
          onTap: () => context.push(AppRoutes.privacyPolicy),
        ),
        AtlasSettingsCard(
          iconAsset: AtlasIcons.setPermissions,
          title: l10n.dataPermissions,
          subtitle: l10n.dataPermissionsSubtitle,
          onTap: () => context.push(AppRoutes.permissionsSettings),
        ),
        AtlasSettingsCard(
          icon: Icons.backup_outlined,
          title: l10n.dataBackup,
          subtitle: l10n.dataBackupSubtitle,
          comingSoon: true,
        ),
        AtlasSettingsCard(
          icon: Icons.download_outlined,
          title: l10n.dataImport,
          subtitle: l10n.dataImportSubtitle,
          comingSoon: true,
        ),
      ],
    );
  }
}
