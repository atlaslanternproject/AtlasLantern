// Sottopagina Impostazioni > Profilo (03/12/2026): username (cambio con le regole
// S13), ritratto (ritaglio come WhatsApp: core/widgets/media/atlas_image_cropper.dart),
// biografia (max 150 caratteri, serve la regola V2: "in arrivo" finché non è
// pubblicata), personaggio principale e anteprima del profilo "in arrivo".
// Q11-6: voce "Traguardi" (pagina features/achievements/).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/app_routes.dart';
import '../../../../core/config/feature_flags.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/widgets/icons/atlas_icon.dart';
import '../../../../core/widgets/settings/atlas_settings_card.dart';
import '../../provider/account_provider.dart';
import '../widgets/account/bio_editor.dart';
import '../widgets/account/change_username_dialog.dart';
import '../widgets/account/profile_photo_section.dart';
import '../widgets/settings_subpage.dart';

class ProfileSettingsPage extends ConsumerStatefulWidget {
  const ProfileSettingsPage({super.key});

  @override
  ConsumerState<ProfileSettingsPage> createState() => _ProfileSettingsPageState();
}

class _ProfileSettingsPageState extends ConsumerState<ProfileSettingsPage> {
  bool _bioOpen = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final username = ref.watch(usernameProvider).value;
    final bio = ref.watch(bioProvider).value ?? '';
    return SettingsSubpage(
      title: l10n.settingsProfile,
      subtitle: l10n.settingsProfileSubtitle,
      children: [
        AtlasSettingsCard(
          iconAsset: AtlasIcons.setProfile,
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
          iconAsset: AtlasIcons.setPortrait,
          title: l10n.profilePhoto,
          subtitle: l10n.profilePhotoSubtitle,
          // Sempre aperto, senza freccia (04/12/2026). Attivo con Storage e regole pubblicate.
          comingSoon: !FeatureFlags.profilePhotoEnabled,
          expanded: true,
          children: const [ProfilePhotoSection()],
        ),
        AtlasSettingsCard(
          iconAsset: AtlasIcons.setBio,
          title: l10n.profileBio,
          subtitle: bio.isEmpty ? l10n.profileBioSubtitle : bio,
          // Serve la regola V2 di firestore.rules (da pubblicare con ok).
          comingSoon: !FeatureFlags.accountRulesV2Published,
          expanded: _bioOpen,
          onTap: () => setState(() => _bioOpen = !_bioOpen),
          children: [BioEditor(initial: bio)],
        ),
        AtlasSettingsCard(
          key: const Key('profile-achievements'),
          iconAsset: AtlasIcons.setAchievements,
          title: l10n.achievementsTitle,
          subtitle: l10n.achievementsProfileSubtitle,
          onTap: () => context.push(AppRoutes.achievements),
        ),
        AtlasSettingsCard(
          iconAsset: AtlasIcons.setMainCharacter,
          title: l10n.profileMainCharacter,
          subtitle: l10n.profileMainCharacterSubtitle,
          comingSoon: true,
          comingSoonMessage: l10n.profileMainCharacterComingSoon,
        ),
        AtlasSettingsCard(
          iconAsset: AtlasIcons.setPreview,
          title: l10n.profilePreview,
          subtitle: l10n.profilePreviewSubtitle,
          comingSoon: true,
        ),
      ],
    );
  }
}
