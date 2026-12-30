// COMPENDIO — dati di tiro di un incantesimo in parole (Revisione, 24/12/2026): lotto,
// tiro per colpire o tiro salvezza, ogni tiro (dadi, tipo, modificatore, turni), dardi o
// raggi, slot superiore e trucchetti. Sotto, nella pagina di revisione, il testo
// dell'incantesimo (approvato, non cambia) per confrontare i numeri.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/l10n_extension.dart';
import '../../../core/theme/atlas_palette.dart';
import '../../../core/theme/atlas_spacing.dart';
import '../../../core/theme/atlas_typography.dart';
import '../../../core/widgets/cards/atlas_card.dart';
import '../../../rules/incantesimi/spell_action.dart';
import 'spell_roll_result.dart';

class SpellActionFacts extends ConsumerWidget {
  const SpellActionFacts({super.key, required this.action});

  final SpellAction action;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final a = action;
    final body = AtlasText.body.copyWith(color: context.atlas.textPrimary);
    final bold = body.copyWith(fontWeight: FontWeight.bold);
    Widget row(String label, String value) => Padding(
      padding: const EdgeInsets.only(bottom: AtlasSpacing.xs),
      child: Text.rich(
        TextSpan(
          style: body,
          children: [
            TextSpan(text: l10n.compFactLabel(label), style: bold),
            TextSpan(text: value),
          ],
        ),
      ),
    );
    String rollText(SpellRollSpec r) => [
      '${r.dice} ${rollKindName(l10n, ref, r, lang)}',
      if (r.addMod) l10n.spellFactAddMod,
      if (r.perTurn) l10n.spellFactPerTurn,
      if (r.onHit) l10n.spellFactOnHit,
      if (r.noCrit) l10n.spellFactNoCrit,
      if (r.noSave) l10n.spellFactNoSave,
      if (r.apart) l10n.spellFactApart,
      if (r.note != null) l10n.spellRollNote(r.note!),
    ].join(', ');
    final up = a.upcast;
    return AtlasCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.spellFactsTitle, style: AtlasText.sectionTitle.copyWith(color: context.atlas.textPrimary)),
          const SizedBox(height: AtlasSpacing.sm),
          Text(l10n.spellFactBatch(a.batch), style: body.copyWith(color: context.atlas.textMuted)),
          if (a.attack != null) Text(l10n.spellFactAttack(a.attack!.name), style: body),
          if (a.save != null) Text([l10n.spellFactSave(codeName(ref, a.save!.code, lang)), if (a.onSave == 'half') l10n.spellFactSaveHalf].join(': '), style: body),
          for (var i = 0; i < a.rolls.length; i++) row(l10n.spellFactRoll(i + 1), rollText(a.rolls[i])),
          if (a.count > 1) row(l10n.spellFactCount, '${a.count}'),
          if (a.cantrip != null) Text(l10n.spellFactCantrip(a.cantrip!), style: body),
          if (a.trigger != null) Text(l10n.spellTrigger(a.trigger!), style: body),
          if (up != null)
            row(
              l10n.spellFactUpcast(up.from, up.every),
              [for (final add in up.add) l10n.spellFactUpcastAdd(add.roll + 1, add.dice?.toString() ?? '${add.flat}'), if (up.count > 0) l10n.spellFactUpcastCount(up.count)].join('; '),
            ),
        ],
      ),
    );
  }
}
