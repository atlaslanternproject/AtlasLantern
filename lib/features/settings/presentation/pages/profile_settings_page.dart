// Sottopagina Impostazioni > Profilo (come AmaterasuTrip): username e ritratto.
// Username: visibile ("@nome"); il cambio è pronto nel sotto-passo 7 ma resta
// "in arrivo" finché le regole nuove non sono pubblicate (FeatureFlags).
// Ritratto: sotto-passo 8, "in arrivo" finché Cloud Storage non è attivo.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/config/feature_flags.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/widgets/settings/atlas_settings_card.dart';
import '../../provider/account_provider.dart';
import '../widgets/account/change_username_dialog.dart';
import '../widgets/account/profile_photo_section.dart';
import '../widgets/settings_subpage.dart';

class ProfileSettingsPage extends ConsumerWidget {
  const ProfileSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final username = ref.watch(usernameProvider).value;
    return SettingsSubpage(
      title: l10n.settingsProfile,
      subtitle: l10n.settingsProfileSubtitle,
      children: [
        AtlasSettingsCard(
          icon: Icons.badge_outlined,
          title: l10n.profileUsername,
          subtitle: username == null
              ? l10n.profileUsernameSubtitle
              : l10n.profileUsernameValue(username),
          // Cambio username: attivo solo con le regole S13 pubblicate.
          comingSoon: !FeatureFlags.accountRulesPublished,
          onTap: username == null
              ? null
              : () => showChangeUsernameDialog(context, username),
        ),
        AtlasSettingsCard(
          icon: Icons.account_circle_outlined,
          title: l10n.profilePhoto,
          subtitle: l10n.profilePhotoSubtitle,
          // Attivo solo con Cloud Storage acceso e regole pubblicate.
          comingSoon: !FeatureFlags.profilePhotoEnabled,
          expanded: true,
          children: const [ProfilePhotoSection()],
        ),
      ],
    );
  }
}
