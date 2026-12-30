// CREAZIONE GUIDATA — passo 5 CARATTERISTICHE (mockup "crea-punteggi"). Fuori dalle campagne
// SOLO la serie standard 15, 14, 13, 12, 10, 8 (REG026, scelta di Yato del 29/12/2026): una frase
// dice che in campagna il metodo lo sceglie il DM (4d6 e acquisto a punti restano nelle regole
// REG027/REG028, non qui). Una carta per caratteristica (creation_ability_card.dart), due per
// riga sul telefono. Si tocca (pop-up con i sei valori: il tocco basta sempre) oppure si tiene
// premuto e si trascina un numero libero, o una carta sull'altra per scambiare i punteggi.
import 'package:flutter/material.dart';
import '../../../../compendium/domain/glossary.dart';
import '../../../../compendium/presentation/glossary/glossary_help.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_layout.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../rules/rules.dart';
import '../../domain/creation_options.dart';
import '../../domain/creation_view.dart';
import '../creation_ability_card.dart';
import '../creation_choice_section.dart';
import '../creation_names.dart';
import '../creation_notice.dart';
import '../creation_widgets.dart';

class AbilitiesStep extends StatelessWidget {
  const AbilitiesStep({super.key, required this.view, required this.onChange});

  final CreationView view;
  final DraftChange onChange;

  void _assign(String ability, int value) => onChange((d) => d.withScores(assignStandardValue(d.scores, ability, value)));

  Future<void> _pick(BuildContext context, String ability, String name) async {
    final value = await showAtlasPopup<int>(
      context,
      (popup) => AtlasPopup(
        title: name,
        content: CreationChips(
          keyPrefix: 'creation-value',
          options: [for (final v in standardArray) CreationOption('$v', '$v')],
          selected: [if (view.draft.scores[ability] case final v?) '$v'],
          onChanged: (l) => Navigator.pop(popup, l.isEmpty ? null : int.parse(l.single)),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(popup), child: Text(popup.l10n.commonCancel))],
      ),
    );
    if (value != null) _assign(ability, value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    final draft = view.draft;
    final names = CreationNames.of(context, view.catalog);
    final primary = view.cls == null ? const <String>[] : classPrimary(view.cls!);
    final free = [for (final v in standardArray) if (!draft.scores.containsValue(v)) v];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Expanded(child: Text(l10n.creationStandardHint(standardArray.join(', ')), style: AtlasText.subtitle.copyWith(color: p.textSecondary))),
        const GlossaryHelpButton(termId: GlossaryTerm.abilityScore),
      ]),
      if (free.isNotEmpty) ...[
        const SizedBox(height: AtlasSpacing.sm),
        // Numeri ancora da usare: si trascinano su una carta (per toccare, si usa la carta).
        Wrap(spacing: AtlasSpacing.sm, runSpacing: AtlasSpacing.sm, children: [for (final v in free) CreationFreeValue(value: v)]),
      ],
      const SizedBox(height: AtlasSpacing.sm),
      LayoutBuilder(builder: (context, c) {
        final cramped = AtlasLayout.isCramped(c.maxWidth, MediaQuery.textScalerOf(context).scale(1));
        final columns = cramped ? 1 : (AtlasLayout.formFactor(c.maxWidth) == AtlasFormFactor.phone ? 2 : 3);
        final width = (c.maxWidth - AtlasSpacing.sm * (columns - 1)) / columns;
        return Wrap(spacing: AtlasSpacing.sm, runSpacing: AtlasSpacing.sm, children: [
          for (final a in Ast.values)
            SizedBox(
              width: width,
              child: CreationAbilityCard(
                key: Key('creation-ability-${a.code}'),
                entry: view.catalog.byId[a.code],
                name: names.entry(a.code),
                base: draft.scores[a.code],
                total: view.scores[a.code],
                star: primary.contains(a.code),
                onTap: () => _pick(context, a.code, names.entry(a.code)),
                onValue: (v) => _assign(a.code, v),
              ),
            ),
        ]);
      }),
      if (primary.isNotEmpty) ...[
        const SizedBox(height: AtlasSpacing.md),
        CreationNotice(info: true, icon: Icons.star_border, title: l10n.creationStarHint),
      ],
    ]);
  }
}
