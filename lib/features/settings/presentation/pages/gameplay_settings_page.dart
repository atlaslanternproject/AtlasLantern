// Sottopagina Impostazioni > Gameplay (03/12/2026).
// In alto la modalità di lancio, la scelta del dado e la prova del tiro
// (GameplayModule, modulo dadi approvato: dettaglio del tiro, critico/fallimento
// e dado fisico per tiro aggiunti su richiesta del proprietario).
// Sotto: animazione dei dadi (3D o 2D veloce), vibrazione, conferma prima di
// applicare danni o effetti, storico dei tiri; "in arrivo": regole opzionali
// personali, suoni, modalità principiante.
// Le scelte si salvano sul dispositivo (gameplay_provider.dart).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/widgets/settings/atlas_settings_card.dart';
import '../../domain/gameplay_settings.dart';
import '../../provider/gameplay_provider.dart';
import '../widgets/gameplay/gameplay_module.dart';
import '../widgets/gameplay/roll_history_card.dart';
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
    Widget toggle(bool value, GameplaySettings Function(bool) change) => Switch(
          value: value,
          activeThumbColor: context.atlas.primary,
          onChanged: (on) => _save(change(on)),
        );
    return SettingsSubpage(
      title: l10n.settingsGameplay,
      subtitle: l10n.settingsGameplaySubtitle,
      children: [
        const GameplayModule(),
        AtlasSettingsCard(
          icon: Icons.view_in_ar_outlined,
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
        AtlasSettingsCard(
          icon: Icons.vibration,
          title: l10n.gameplayVibration,
          subtitle: l10n.gameplayVibrationSubtitle,
          onTap: () => _save(g.copyWith(vibration: !g.vibration)),
          trailing: toggle(g.vibration, (on) => g.copyWith(vibration: on)),
        ),
        AtlasSettingsCard(
          icon: Icons.fact_check_outlined,
          title: l10n.gameplayConfirmApply,
          subtitle: l10n.gameplayConfirmApplySubtitle,
          onTap: () => _save(g.copyWith(confirmApply: !g.confirmApply)),
          trailing: toggle(g.confirmApply, (on) => g.copyWith(confirmApply: on)),
        ),
        const RollHistoryCard(),
        AtlasSettingsCard(
          icon: Icons.rule_folder_outlined,
          title: l10n.gameplayOptionalRules,
          subtitle: l10n.gameplayOptionalRulesSubtitle,
          comingSoon: true,
        ),
        AtlasSettingsCard(
          icon: Icons.volume_up_outlined,
          title: l10n.gameplaySounds,
          subtitle: l10n.gameplaySoundsSubtitle,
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
