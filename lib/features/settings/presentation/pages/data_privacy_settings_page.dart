// Sottopagina Impostazioni > Dati e privacy (03/12/2026):
// - Cosa salviamo e dove: riepilogo in parole semplici (testo fisso);
// - Esporta i miei dati (file JSON: data_export_card.dart);
// - Su questo dispositivo: connessione, spazio usato, Svuota cache;
// - Informativa privacy (approvata) e Termini d'uso ("in arrivo" finché il
//   proprietario non approva la bozza: FeatureFlags.termsApproved);
// - "in arrivo": cestino (30 giorni), backup e importa (icone del proprietario, 07/12/2026).
// 04/12/2026: compendio offline spostato in Gameplay; icone del proprietario.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/app_routes.dart';
import '../../../../core/config/feature_flags.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/widgets/icons/atlas_icon.dart';
import '../../../../core/widgets/settings/atlas_settings_card.dart';
import '../widgets/data/data_export_card.dart';
import '../widgets/data/device_data_card.dart';
import '../widgets/settings_subpage.dart';

class DataPrivacySettingsPage extends StatefulWidget {
  const DataPrivacySettingsPage({super.key});

  @override
  State<DataPrivacySettingsPage> createState() => _DataPrivacySettingsPageState();
}

class _DataPrivacySettingsPageState extends State<DataPrivacySettingsPage> {
  bool _summaryOpen = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    AtlasSettingsCard soon(String iconAsset, String title, String subtitle) =>
        AtlasSettingsCard(iconAsset: iconAsset, title: title, subtitle: subtitle, comingSoon: true);
    return SettingsSubpage(
      title: l10n.settingsDataPrivacy,
      subtitle: l10n.settingsDataPrivacySubtitle,
      children: [
        AtlasSettingsCard(
          iconAsset: AtlasIcons.setInformation,
          title: l10n.dataWhatWeStore,
          subtitle: l10n.dataWhatWeStoreSubtitle,
          expanded: _summaryOpen,
          onTap: () => setState(() => _summaryOpen = !_summaryOpen),
          children: [
            Text(l10n.dataWhatWeStoreBody, style: TextStyle(color: context.atlas.textSecondary)),
          ],
        ),
        const DataExportCard(),
        const DeviceDataCard(),
        AtlasSettingsCard(
          iconAsset: AtlasIcons.setPrivacy,
          title: l10n.dataPrivacyPolicy,
          subtitle: l10n.dataPrivacyPolicySubtitle,
          comingSoon: !FeatureFlags.privacyPolicyApproved,
          onTap: () => context.push(AppRoutes.privacyPolicy),
        ),
        AtlasSettingsCard(
          iconAsset: AtlasIcons.setTerms,
          title: l10n.dataTerms,
          subtitle: l10n.dataTermsSubtitle,
          // "In arrivo" finché il proprietario non approva la bozza.
          comingSoon: !FeatureFlags.termsApproved,
          onTap: () => context.push(AppRoutes.terms),
        ),
        soon(AtlasIcons.setTrash, l10n.dataTrash, l10n.dataTrashSubtitle),
        soon(AtlasIcons.setBackup, l10n.dataBackup, l10n.dataBackupSubtitle),
        soon(AtlasIcons.setImport, l10n.dataImport, l10n.dataImportSubtitle),
      ],
    );
  }
}
