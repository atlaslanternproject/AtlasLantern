// Riga dell'esito di un tiro (Motore di base, 08/12/2026), sotto il totale del
// riquadro unico (dice_roll_result_view.dart):
// - "Con vantaggio" / "Con svantaggio" se il tiro li aveva;
// - "Contro CD 15: Successo" — oppure solo "Successo" se il DM ha nascosto la CD;
// - icona + parola (mai solo il colore). L'esito lo calcola lib/rules/outcome.dart.
// Se il calcolo non riesce la riga non compare e il tiro resta valido.
import 'package:flutter/material.dart';
import '../../../l10n/app_localizations.dart';
import '../../../rules/advantage.dart';
import '../../l10n/l10n_extension.dart';
import '../../theme/atlas_palette.dart';
import '../../theme/atlas_spacing.dart';
import '../../theme/atlas_typography.dart';
import '../dice_roll_result.dart';

/// Testo della modalità ("Con vantaggio"), o null se il tiro era normale.
String? rollModeText(AppLocalizations l10n, DiceRollResult r) => switch (r.mode) {
      RollMode.advantage => l10n.rollModeAdvantage,
      RollMode.disadvantage => l10n.rollModeDisadvantage,
      RollMode.normal => null,
    };

/// Testo dell'esito ("Contro CD 15: Successo" / "Successo"), o null senza CD.
String? rollOutcomeText(AppLocalizations l10n, DiceRollResult r) {
  final o = r.outcome;
  if (o == null) return null;
  final word = o.isSuccess ? l10n.rollSuccess : l10n.rollFailure;
  return o.targetHidden ? word : l10n.rollOutcomeVsDc(o.target, word);
}

class DiceRollOutcomeLine extends StatelessWidget {
  const DiceRollOutcomeLine({super.key, required this.result});

  final DiceRollResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final mode = rollModeText(l10n, result);
    final text = rollOutcomeText(l10n, result);
    final success = result.outcome?.isSuccess ?? false;
    final color = success ? context.atlas.success : context.atlas.error;
    return Column(children: [
      if (mode != null)
        Text(mode, style: AtlasText.lead.copyWith(color: context.atlas.textSecondary)),
      if (text != null) ...[
        const SizedBox(height: AtlasSpacing.sm),
        Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(success ? Icons.check_circle_outline : Icons.cancel_outlined, color: color),
          const SizedBox(width: AtlasSpacing.sm),
          Flexible(child: Text(text, style: AtlasText.optionTitle.copyWith(color: color))),
        ]),
      ],
    ]);
  }
}
