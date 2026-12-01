// Sottopagina Impostazioni > Profilo (come AmaterasuTrip): username e ritratto.
// Oggi "in arrivo": username visibile nel sotto-passo 6, cambio username nel 7
// (regole nuove, S13), ritratto nel sotto-passo 8 (Storage).
import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/widgets/settings/atlas_settings_card.dart';
import '../widgets/settings_subpage.dart';

class ProfileSettingsPage extends StatelessWidget {
  const ProfileSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SettingsSubpage(
      title: l10n.settingsProfile,
      subtitle: l10n.settingsProfileSubtitle,
      children: [
        AtlasSettingsCard(
          icon: Icons.badge_outlined,
          title: l10n.profileUsername,
          subtitle: l10n.profileUsernameSubtitle,
          comingSoon: true,
        ),
        AtlasSettingsCard(
          icon: Icons.account_circle_outlined,
          title: l10n.profilePhoto,
          subtitle: l10n.profilePhotoSubtitle,
          comingSoon: true,
        ),
      ],
    );
  }
}
