// COMPENDIO — "Tira" di un'azione di un MOSTRO (29/12/2026, Parte 4, disegno "mostro"): tiro per
// colpire con rollDice (d20 + bonus, segue Torre > Gameplay) e poi i dadi di danno del colpo
// (raddoppiati con il 20 naturale, REG017); su Manuale si scrive il totale dei dadi veri
// (askRealDiceTotals). Il risultato si spiega in un pop-up e non si applica a nessuno.
// Lettura dell'azione: compendium/domain/monster_attack.dart.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/dice/dice_provider.dart';
import '../../../core/dice/dice_type.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/feedback/atlas_popup.dart';
import '../../../features/settings/presentation/widgets/gameplay/dice_roll_action.dart';
import '../../domain/monster_attack.dart';
import '../spell/spell_roll_result.dart' show codeName;

DiceType _type(int sides) => DiceType.values.firstWhere((t) => t.sides == sides, orElse: () => DiceType.d6);

Future<void> rollMonsterAction(BuildContext context, WidgetRef ref, String name, MonsterAttack a) async {
  final l10n = context.l10n;
  final lang = Localizations.localeOf(context).languageCode;
  final lines = <String>[];
  var crit = false;
  if (a.bonus != null) {
    final r = await rollDice(context, ref, DiceType.d20, modifier: a.bonus!);
    if (r == null || !context.mounted) return;
    crit = r.result.isCritical;
    final b = a.bonus!;
    lines.add(l10n.monsterRollHit('${r.result.naturalRoll} ${b < 0 ? '−' : '+'} ${b.abs()}', r.result.total));
    if (crit) lines.add(l10n.monsterRollCritical);
  }
  final groups = [for (final d in a.damage) (d.diceToRoll(critical: crit), d.sides)];
  List<int>? sums;
  if (groups.isNotEmpty) {
    final real = rollsWithRealDice(ref);
    if (real) {
      sums = await askRealDiceTotals(context, groups);
      if (sums == null || !context.mounted) return;
    } else {
      final dice = ref.read(diceServiceProvider);
      sums = [
        for (final (n, s) in groups) [for (var i = 0; i < n; i++) dice.roll(_type(s)).naturalRoll].fold<int>(0, (x, y) => x + y),
      ];
    }
    var total = 0;
    for (var i = 0; i < a.damage.length; i++) {
      final d = a.damage[i];
      final value = (sums[i] + d.modifier) < 0 ? 0 : sums[i] + d.modifier;
      total += value;
      final mod = d.modifier == 0 ? '' : ' ${d.modifier > 0 ? '+' : '−'} ${d.modifier.abs()}';
      lines.add(l10n.spellRollLine(codeName(ref, d.type.code, lang), '${sums[i]} (${groups[i].$1}d${d.sides})$mod', value));
    }
    if (a.damage.length > 1) lines.add(l10n.spellRollTotal(total));
  } else if (a.bonus != null) {
    lines.add(l10n.monsterRollFixed);
  }
  if (a.hasAlternative) lines.add(l10n.monsterRollAlternative);
  if (!context.mounted) return;
  final body = AtlasText.body.copyWith(color: context.atlas.textPrimary);
  final muted = AtlasText.body.copyWith(color: context.atlas.textMuted);
  await showAtlasPopup<void>(
    context,
    (c) => AtlasPopup(
      title: name,
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (final l in lines) Padding(padding: const EdgeInsets.only(bottom: AtlasSpacing.xs), child: Text(l, style: body)),
        const SizedBox(height: AtlasSpacing.sm),
        Text(l10n.spellRollNotApplied, style: muted),
      ]),
      actions: [AtlasPopupButton(text: c.l10n.commonUnderstood, onPressed: () => Navigator.pop(c))],
    ),
  );
}
