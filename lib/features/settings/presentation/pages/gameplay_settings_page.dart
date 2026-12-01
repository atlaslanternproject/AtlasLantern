// Sottopagina Impostazioni > Gameplay (unica: il doppione gameplay_page.dart è stato tolto).
// In alto la modalità di lancio, la scelta del dado e il test dei dadi
// (GameplayModule, logica invariata: modulo dadi approvato).
// Sotto, le voci "in arrivo": Unità di misura, Suoni, Vibrazione, Modalità principiante.
import 'package:flutter/material.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/widgets/settings/atlas_settings_card.dart';
import '../widgets/gameplay/gameplay_module.dart';
import '../widgets/settings_subpage.dart';

class GameplaySettingsPage extends StatelessWidget {
  const GameplaySettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SettingsSubpage(
      title: l10n.settingsGameplay,
      subtitle: l10n.settingsGameplaySubtitle,
      children: [
        const GameplayModule(),
        AtlasSettingsCard(
          icon: Icons.straighten,
          title: l10n.gameplayUnits,
          subtitle: l10n.gameplayUnitsSubtitle,
          comingSoon: true,
        ),
        AtlasSettingsCard(
          icon: Icons.volume_up_outlined,
          title: l10n.gameplaySounds,
          subtitle: l10n.gameplaySoundsSubtitle,
          comingSoon: true,
        ),
        AtlasSettingsCard(
          icon: Icons.vibration,
          title: l10n.gameplayVibration,
          subtitle: l10n.gameplayVibrationSubtitle,
          comingSoon: true,
        ),
        AtlasSettingsCard(
          icon: Icons.school_outlined,
          title: l10n.gameplayBeginnerMode,
          subtitle: l10n.gameplayBeginnerModeSubtitle,
          comingSoon: true,
        ),
      ],
    );
  }
}
