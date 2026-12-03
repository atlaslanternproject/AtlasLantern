// Impostazioni → Gameplay: prova di un tiro con il dado scelto.
// Automatico: tira l'app (dice_service.dart). Manuale: il giocatore scrive il dado
// fisico nel pop-up (manual_roll_popup.dart). Sotto compare il risultato naturale.
// Colori, spazi, angoli e testi dai token del tema.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/dice/dice_mode.dart';
import '../../../../../core/dice/dice_provider.dart';
import '../../../../../core/dice/dice_type_provider.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_radius.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/theme/atlas_typography.dart';
import '../../../provider/settings_provider.dart';
import 'manual_roll_popup.dart';

class DiceTestSection extends ConsumerStatefulWidget {
  const DiceTestSection({super.key});

  @override
  ConsumerState<DiceTestSection> createState() => _DiceTestSectionState();
}

class _DiceTestSectionState extends ConsumerState<DiceTestSection> {
  int? result;

  Future<void> _rollDice() async {
    final dice = ref.read(diceTypeProvider);
    if (ref.read(settingsControllerProvider) == DiceMode.automatic) {
      setState(() => result = ref.read(diceServiceProvider).roll(dice).total);
      return;
    }
    final value = await showManualRollPopup(context, dice);
    if (value != null && mounted) setState(() => result = value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dice = ref.watch(diceTypeProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElevatedButton.icon(
          icon: const Icon(Icons.casino),
          label: Text(l10n.diceTestRoll(dice.name)),
          onPressed: _rollDice,
        ),
        if (result != null) ...[
          const SizedBox(height: AtlasSpacing.lg),
          Container(
            padding: const EdgeInsets.all(AtlasSpacing.lg),
            decoration: BoxDecoration(
              color: context.atlas.primary.withValues(alpha: .2),
              borderRadius: BorderRadius.circular(AtlasRadius.md),
              border: Border.all(color: context.atlas.primary),
            ),
            child: Column(
              children: [
                Text(
                  l10n.diceTestNaturalResult,
                  style: TextStyle(color: context.atlas.textSecondary),
                ),
                const SizedBox(height: AtlasSpacing.sm),
                Text(
                  '$result',
                  style: AtlasText.rollResult.copyWith(color: context.atlas.textPrimary),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
