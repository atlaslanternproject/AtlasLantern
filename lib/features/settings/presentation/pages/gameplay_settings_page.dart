// Sottopagina Impostazioni > Gameplay (03/12/2026; riordinata il 04/12/2026).
// In alto la modalità di lancio, la scelta del dado e la prova del tiro
// (GameplayModule, modulo dadi approvato).
// Q11-2: in alto un suggerimento di Lucien (una volta); sotto i dadi la card "Lucien"
// (suggerimenti acceso/spento e "Ripristina i suggerimenti").
// Q11-6: sotto Lucien l'interruttore "Avvisi dei traguardi".
// Sotto: animazione dei dadi (3D o 2D veloce), storico dei tiri,
// Distanze e Pesi (spostati da Lingua), compendio offline e modalità principiante
// "in arrivo".
// Tolti il 04/12/2026 (annotato in docs/PROGRESS.md): "Conferma prima di applicare"
// (ora sempre attiva) e "Regole opzionali" (andranno nelle impostazioni della
// campagna); Vibrazione e Suoni sono in Notifiche.
// Le scelte si salvano sul dispositivo (gameplay_provider.dart).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/widgets/icons/atlas_icon.dart';
import '../../../../core/widgets/settings/atlas_settings_card.dart';
import '../../domain/gameplay_settings.dart';
import '../../provider/gameplay_provider.dart';
import '../../../../core/widgets/mascot/lucien_mood.dart';
import '../../../achievements/presentation/achievements_switch_card.dart';
import '../../../mascot/presentation/lucien_settings_card.dart';
import '../../../mascot/presentation/lucien_tip.dart';
import '../widgets/gameplay/gameplay_module.dart';
import '../widgets/gameplay/roll_history_card.dart';
import '../widgets/regional_settings_section.dart';
import '../widgets/settings_option_tile.dart';
import '../widgets/settings_subpage.dart';

class GameplaySettingsPage extends ConsumerStatefulWidget {
  const GameplaySettingsPage({super.key});

  @override
  ConsumerState<GameplaySettingsPage> createState() => _GameplaySettingsPageState();
}

class _GameplaySettingsPageState extends ConsumerState<GameplaySettingsPage> {
  bool _animationOpen = false;

  void _save(GameplaySettings value) => ref.read(gameplayProvider.notifier).update(value);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final g = ref.watch(gameplayProvider);
    String animationName(String a) =>
        a == GameplaySettings.animation3d ? l10n.gameplayAnimation3d : l10n.gameplayAnimationFast2d;
    return SettingsSubpage(
      title: l10n.settingsGameplay,
      subtitle: l10n.settingsGameplaySubtitle,
      children: [
        LucienTip(id: LucienTips.dice, text: l10n.tipDice, mood: LucienMood.ghigno),
        const GameplayModule(),
        const LucienSettingsCard(),
        const AchievementsSwitchCard(),
        AtlasSettingsCard(
          iconAsset: AtlasIcons.setDice,
          title: l10n.gameplayAnimation,
          subtitle: animationName(g.diceAnimation),
          expanded: _animationOpen,
          onTap: () => setState(() => _animationOpen = !_animationOpen),
          children: [
            for (final a in GameplaySettings.animations)
              Padding(
                padding: const EdgeInsets.only(bottom: AtlasSpacing.sm),
                child: SettingsOptionTile(
                  title: animationName(a),
                  subtitle: a == GameplaySettings.animation3d
                      ? l10n.gameplayAnimation3dSubtitle
                      : l10n.gameplayAnimationFast2dSubtitle,
                  selected: a == g.diceAnimation,
                  onTap: () => _save(g.copyWith(diceAnimation: a)),
                ),
              ),
          ],
        ),
        const RollHistoryCard(),
        const RegionalSettingsSection(kinds: RegionalSettingsSection.unitKinds),
        AtlasSettingsCard(
          iconAsset: AtlasIcons.setOffline,
          title: l10n.dataOfflineCompendium,
          subtitle: l10n.dataOfflineCompendiumSubtitle,
          comingSoon: true,
        ),
        AtlasSettingsCard(
          iconAsset: AtlasIcons.setBeginner,
          title: l10n.gameplayBeginnerMode,
          subtitle: l10n.gameplayBeginnerModeSubtitle,
          comingSoon: true,
        ),
      ],
    );
  }
}
