// Impostazioni → Gameplay: prova di un tiro con il dado scelto (03/12/2026).
// - modificatore con − e + (per vedere il dettaglio "14 + 5 = 19"): pulsanti 48 px
//   ben visibili, valore con il vero segno "−" e il "+" esplicito (04/12/2026);
// - "Lancia" segue la modalità di Gameplay: con il dado fisico apre subito il campo
//   per scrivere il numero (tolto il pulsante "Questa volta…", 04/12/2026);
// - il tiro passa dal motore unico (dice_roll_action.dart) e il risultato dal
//   riquadro unico (core/dice/widgets/dice_roll_result_view.dart).
// - in modalità sviluppatore e con il d20: vantaggio/svantaggio e CD del Motore di
//   base (roll_engine_dev_options.dart, 08/12/2026).
// Colori, spazi e testi dai token del tema e dalle traduzioni.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../compendium/domain/condition_effects.dart';
import '../../../../../compendium/providers/compendium_providers.dart';
import '../../../../../core/dice/dice_type.dart';
import '../../../../../core/dice/dice_type_provider.dart';
import '../../../../../core/dice/widgets/dice_roll_result_view.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_layout.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/theme/atlas_typography.dart';
import '../../../domain/roll_history_entry.dart';
import '../../../provider/dev_mode_provider.dart';
import '../../../provider/gameplay_provider.dart';
import 'dice_roll_action.dart';
import 'roll_engine_dev_options.dart';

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
  RollEngineOptions _engine = const RollEngineOptions();

  /// Opzioni del Motore attive solo in modalità sviluppatore e con il d20.
  bool get _engineOn =>
      ref.read(devModeProvider).enabled && ref.read(diceTypeProvider) == DiceType.d20;

  Future<void> _roll() async {
    final dice = ref.read(diceTypeProvider);
    final o = _engineOn ? _engine : const RollEngineOptions();
    // Condizioni (dal compendio) + modalità scelta → modalità finale della prova.
    final mode = o.conditions.isEmpty
        ? o.mode
        : modeWithConditions(o.mode, o.conditions,
            conditionEffectsFrom(ref.read(compendiumProvider).value?.byId.values ?? const []));
    final entry = await rollDice(context, ref, dice,
        modifier: _modifier, mode: mode, dc: o.dc, dcHidden: o.dcHidden);
    if (entry != null && mounted) setState(() => _last = entry);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dice = ref.watch(diceTypeProvider);
    // Segno vero: "+5", "−3" (meno tipografico), "0".
    final value = _modifier == 0 ? '0' : '${_modifier > 0 ? '+' : '−'}${_modifier.abs()}';
    Widget step(String tooltip, IconData icon, VoidCallback? onPressed) => IconButton.outlined(
          tooltip: tooltip,
          onPressed: onPressed,
          icon: Icon(icon),
          color: context.atlas.primary,
          style: IconButton.styleFrom(
            minimumSize: const Size.square(AtlasLayout.minTouchTarget),
            side: BorderSide(
                color: onPressed == null ? context.atlas.border : context.atlas.primary, width: 2),
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(l10n.rollModifier,
                  style: AtlasText.lead.copyWith(color: context.atlas.textPrimary)),
            ),
            step(l10n.rollModifierDown, Icons.remove,
                _modifier > _minModifier ? () => setState(() => _modifier--) : null),
            SizedBox(
              width: AtlasLayout.minTouchTarget + AtlasSpacing.md,
              child: Text(value,
                  textAlign: TextAlign.center,
                  style: AtlasText.sectionTitle.copyWith(color: context.atlas.textPrimary)),
            ),
            step(l10n.rollModifierUp, Icons.add,
                _modifier < _maxModifier ? () => setState(() => _modifier++) : null),
          ],
        ),
        if (ref.watch(devModeProvider).enabled && dice == DiceType.d20) ...[
          const SizedBox(height: AtlasSpacing.md),
          RollEngineDevOptions(value: _engine, onChanged: (v) => setState(() => _engine = v)),
        ],
        const SizedBox(height: AtlasSpacing.sm),
        ElevatedButton.icon(
          icon: const Icon(Icons.casino),
          label: Text(l10n.diceTestRoll(dice.name)),
          onPressed: _roll,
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
