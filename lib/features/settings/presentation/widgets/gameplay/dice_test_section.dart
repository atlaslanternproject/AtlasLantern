// Impostazioni → Gameplay: prova di un tiro con il dado scelto (03/12/2026).
// - modificatore con − e + (per vedere il dettaglio "14 + 5 = 19");
// - "Lancia" segue la modalità di Gameplay; il secondo pulsante sceglie l'altra
//   strada SOLO per questo tiro (dado fisico o tiro dell'app);
// - il tiro passa dal motore unico (dice_roll_action.dart) e il risultato dal
//   riquadro unico (core/dice/widgets/dice_roll_result_view.dart).
// Colori, spazi e testi dai token del tema e dalle traduzioni.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/dice/dice_mode.dart';
import '../../../../../core/dice/dice_type_provider.dart';
import '../../../../../core/dice/widgets/dice_roll_result_view.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/theme/atlas_typography.dart';
import '../../../domain/roll_history_entry.dart';
import '../../../provider/gameplay_provider.dart';
import '../../../provider/settings_provider.dart';
import 'dice_roll_action.dart';

/// Limiti del modificatore di prova.
const int _minModifier = -10;
const int _maxModifier = 20;

class DiceTestSection extends ConsumerStatefulWidget {
  const DiceTestSection({super.key});

  @override
  ConsumerState<DiceTestSection> createState() => _DiceTestSectionState();
}

class _DiceTestSectionState extends ConsumerState<DiceTestSection> {
  RollHistoryEntry? _last;
  int _modifier = 0;

  Future<void> _roll({bool? physical}) async {
    final dice = ref.read(diceTypeProvider);
    final entry = await rollDice(context, ref, dice, modifier: _modifier, physical: physical);
    if (entry != null && mounted) setState(() => _last = entry);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dice = ref.watch(diceTypeProvider);
    final manual = ref.watch(settingsControllerProvider) == DiceMode.manual;
    final sign = _modifier >= 0 ? '+' : '−';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(l10n.rollModifier,
                  style: AtlasText.lead.copyWith(color: context.atlas.textPrimary)),
            ),
            IconButton(
              tooltip: l10n.rollModifierDown,
              onPressed: _modifier > _minModifier ? () => setState(() => _modifier--) : null,
              icon: const Icon(Icons.remove_circle_outline),
            ),
            Text('$sign${_modifier.abs()}',
                style: AtlasText.sectionTitle.copyWith(color: context.atlas.textPrimary)),
            IconButton(
              tooltip: l10n.rollModifierUp,
              onPressed: _modifier < _maxModifier ? () => setState(() => _modifier++) : null,
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
        const SizedBox(height: AtlasSpacing.sm),
        ElevatedButton.icon(
          icon: const Icon(Icons.casino),
          label: Text(l10n.diceTestRoll(dice.name)),
          onPressed: _roll,
        ),
        const SizedBox(height: AtlasSpacing.sm),
        OutlinedButton.icon(
          icon: Icon(manual ? Icons.phone_android : Icons.front_hand_outlined),
          label: Text(manual ? l10n.rollUseApp : l10n.rollUsePhysical),
          onPressed: () => _roll(physical: !manual),
        ),
        if (_last case final last?) ...[
          const SizedBox(height: AtlasSpacing.lg),
          DiceRollResultView(
            key: ValueKey(last.at),
            result: last.result,
            physical: last.physical,
            animation: ref.watch(gameplayProvider).diceAnimation,
          ),
        ],
      ],
    );
  }
}
