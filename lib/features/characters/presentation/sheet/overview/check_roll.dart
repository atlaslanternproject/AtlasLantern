// SCHEDA — "Tira" di una prova: abilità, caratteristica, iniziativa o tiro salvezza (disegno
// "scheda-abilita", 31/12/2026). d20 + bonus con rollDice (segue Torre > Gameplay), contando
// condizioni e Indebolimento. Mostra il totale: se basta lo dice il DM.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/dice/dice_type.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../../rules/rules.dart';
import '../../../../settings/presentation/widgets/gameplay/dice_roll_action.dart';
import '../../../domain/state/state_effects.dart';

Future<void> rollCheck(BuildContext context, WidgetRef ref,
    {required String name, required int bonus, required D20TestKind kind, required Ast ability, required StateEffects effects}) async {
  final l10n = context.l10n;
  final fx = kind == D20TestKind.save ? effects.save(ability) : effects.check(ability);
  final good = fx.advantage > 0, bad = fx.disadvantage > 0;
  final total = bonus + effects.d20;
  final r = await rollDice(context, ref, DiceType.d20, modifier: total, mode: good == bad ? RollMode.normal : (good ? RollMode.advantage : RollMode.disadvantage));
  if (r == null || !context.mounted) return;
  await showAtlasPopup<void>(
    context,
    (c) => AtlasPopup(
      key: const Key('check-result'),
      title: name,
      message: [
        '${r.result.naturalRoll} ${total < 0 ? '−' : '+'} ${total.abs()} = ${r.result.total}',
        if (fx.autoFail) l10n.checkAutoFail,
        if (bad) l10n.playAttackState('disadvantage'),
        if (good) l10n.playAttackState('advantage'),
        if (effects.d20 < 0) l10n.playAttackExhaustion(effects.d20),
        l10n.checkDmDecides,
      ].join('\n\n'),
      actions: [AtlasPopupButton(text: l10n.commonUnderstood, onPressed: () => Navigator.pop(c))],
    ),
  );
}
