// COMPENDIO — il "Tira" di un ATTACCO, uno solo per mostri e personaggi (31/12/2026): tiro per
// colpire con rollDice (d20 + bonus, segue Torre > Gameplay) e poi i dadi di danno (raddoppiati con
// il 20 naturale, REG017); su Manuale si scrive il totale dei dadi veri (askRealDiceTotals). Con più
// raggi ([times]) ognuno ha il suo tiro. Il risultato si spiega in un pop-up e non si applica a
// nessuno. Se cambi qualcosa qui, cambia per i mostri E per la scheda.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/dice/dice_provider.dart';
import '../../core/dice/dice_type.dart';
import '../../core/l10n/l10n_extension.dart';
import '../../core/theme/atlas_palette.dart';
import '../../core/theme/atlas_spacing.dart';
import '../../core/theme/atlas_typography.dart';
import '../../core/widgets/feedback/atlas_popup.dart';
import '../../features/settings/presentation/widgets/gameplay/dice_roll_action.dart';
import '../../rules/rules.dart';
import 'spell/spell_roll_result.dart' show codeName;

DiceType _type(int sides) => DiceType.values.firstWhere((t) => t.sides == sides, orElse: () => DiceType.d6);

/// [bonus] null = niente tiro per colpire (tiro salvezza del bersaglio). [notes] = frasi in fondo.
Future<void> rollAttack(
  BuildContext context,
  WidgetRef ref, {
  required String name,
  required int? bonus,
  required List<AttackDamage> damage,
  int times = 1,
  RollMode mode = RollMode.normal,
  List<String> notes = const [],
}) async {
  final l10n = context.l10n;
  final lang = Localizations.localeOf(context).languageCode;
  final lines = <String>[];
  for (var n = 1; n <= times; n++) {
    if (times > 1) lines.add(l10n.spellRollInstance(n));
    var crit = false;
    if (bonus != null) {
      final r = await rollDice(context, ref, DiceType.d20, modifier: bonus, mode: mode);
      if (r == null || !context.mounted) return;
      crit = r.result.isCritical;
      lines.add(l10n.monsterRollHit('${r.result.naturalRoll} ${bonus < 0 ? '−' : '+'} ${bonus.abs()}', r.result.total));
      if (crit) lines.add(l10n.monsterRollCritical);
    }
    final rolled = [for (final d in damage) if (d.count > 0) d];
    final dice = [for (final d in rolled) (d.diceToRoll(critical: crit), d.sides)];
    var sums = const <int>[];
    if (dice.isNotEmpty) {
      if (rollsWithRealDice(ref)) {
        final real = await askRealDiceTotals(context, dice);
        if (real == null || !context.mounted) return;
        sums = real;
      } else {
        final service = ref.read(diceServiceProvider);
        sums = [
          for (final d in rolled) [for (var i = 0; i < d.diceToRoll(critical: crit); i++) d.die(service.roll(_type(d.sides)).naturalRoll)].fold<int>(0, (x, y) => x + y),
        ];
      }
    }
    var total = 0, next = 0;
    for (final d in damage) {
      final rolled = d.count > 0 ? sums[next] : 0;
      final value = d.total(rolled);
      total += value;
      final kind = d.type == null ? l10n.spellKindDamageChoiceShort : codeName(ref, d.type!.code, lang);
      final mod = d.modifier == 0 ? '' : ' ${d.modifier > 0 ? '+' : '−'} ${d.modifier.abs()}';
      lines.add(l10n.spellRollLine(kind, d.count > 0 ? '$rolled (${dice[next].$1}d${d.sides})$mod' : '${d.modifier}', value));
      if (d.count > 0) next++;
    }
    if (damage.length > 1) lines.add(l10n.spellRollTotal(total));
  }
  lines.addAll(notes);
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
