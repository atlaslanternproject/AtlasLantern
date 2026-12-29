// CREAZIONE GUIDATA — passo 5 CARATTERISTICHE (mockup "crea-punteggi"). Fuori dalle campagne
// SOLO la serie standard 15, 14, 13, 12, 10, 8 (REG026, scelta di Yato del 29/12/2026): nessuna
// scelta del metodo a schermo, una frase dice che in campagna il metodo lo sceglie il DM (4d6 e
// acquisto a punti restano nelle regole REG027/REG028, non qui). Una carta per caratteristica:
// tocco = pop-up con i sei valori (un valore già usato si scambia); sotto, il punteggio con
// l'aumento del background (REG054, max 20) e il modificatore (REG002). La stella segna le
// caratteristiche primarie della classe scelta (dati della classe).
import 'package:flutter/material.dart';
import '../../../../compendium/domain/compendium_entry.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_layout.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_radius.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../rules/rules.dart';
import '../../domain/creation_draft.dart';
import '../../../../compendium/domain/glossary.dart';
import '../../../../compendium/presentation/glossary/glossary_help.dart';
import '../../domain/creation_options.dart';

class AbilitiesStep extends StatelessWidget {
  const AbilitiesStep({super.key, required this.draft, required this.visible, required this.onChange});

  final CreationDraft draft;
  final List<CompendiumEntry> visible;
  final ValueChanged<CreationDraft Function(CreationDraft)> onChange;

  Future<void> _pick(BuildContext context, Ast a, String name) async {
    final l10n = context.l10n;
    final value = await showAtlasPopup<int>(
      context,
      (popup) => AtlasPopup(
        title: name,
        content: Wrap(spacing: AtlasSpacing.sm, runSpacing: AtlasSpacing.xs, children: [
          for (final v in standardArray)
            ChoiceChip(
              key: Key('creation-value-$v'),
              materialTapTargetSize: MaterialTapTargetSize.padded,
              label: Text('$v'),
              selected: draft.scores[a.code] == v,
              onSelected: (_) => Navigator.pop(popup, v),
            ),
        ]),
        actions: [TextButton(onPressed: () => Navigator.pop(popup), child: Text(l10n.commonCancel))],
      ),
    );
    if (value != null) onChange((d) => d.withScores(assignStandardValue(d.scores, a.code, value)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    final lang = Localizations.localeOf(context).languageCode;
    String name(String id) => visible.where((e) => e.id == id).firstOrNull?.displayName(lang) ?? l10n.ruleAbilityName(id);
    final cls = visible.where((e) => e.id == draft.classId).firstOrNull;
    final bg = visible.where((e) => e.id == draft.backgroundId).firstOrNull;
    final primary = cls == null ? const <String>[] : classPrimary(cls);
    final finals = scoresWithBackground(draft.scores, bg, draft.bgIncrease);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      // Glossario (29/12/2026): "?" su punteggio e modificatore.
      Row(children: [
        Expanded(child: Text(l10n.creationStandardHint(standardArray.join(', ')), style: AtlasText.body.copyWith(color: p.textSecondary))),
        const GlossaryHelpButton(termId: GlossaryTerm.abilityScore),
      ]),
      const SizedBox(height: AtlasSpacing.sm),
      LayoutBuilder(builder: (context, c) {
        final columns = (c.maxWidth / (220 * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.5))).floor().clamp(1, 3);
        final width = (c.maxWidth - AtlasSpacing.sm * (columns - 1)) / columns;
        return Wrap(spacing: AtlasSpacing.sm, runSpacing: AtlasSpacing.sm, children: [
          for (final a in Ast.values)
            SizedBox(
              width: width,
              child: _AbilityCard(
                name: name(a.code),
                base: draft.scores[a.code],
                total: finals[a.code],
                star: primary.contains(a.code),
                onTap: () => _pick(context, a, name(a.code)),
                key: Key('creation-ability-${a.code}'),
              ),
            ),
        ]);
      }),
      if (primary.isNotEmpty) ...[
        const SizedBox(height: AtlasSpacing.sm),
        Row(children: [
          Icon(Icons.star, color: p.gold, size: 20),
          const SizedBox(width: AtlasSpacing.sm),
          Expanded(child: Text(l10n.creationStarHint, style: AtlasText.subtitle.copyWith(color: p.textSecondary))),
        ]),
      ],
    ]);
  }
}

class _AbilityCard extends StatelessWidget {
  const _AbilityCard({super.key, required this.name, required this.base, required this.total, required this.star, required this.onTap});

  final String name;
  final int? base;
  final int? total;
  final bool star;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    final l10n = context.l10n;
    final score = total ?? base;
    final bonus = base != null && total != null && total != base ? total! - base! : 0;
    return Material(
      color: p.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AtlasRadius.md),
        side: BorderSide(color: star ? p.gold : p.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AtlasRadius.md),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AtlasLayout.minTouchTarget),
          child: Padding(
            padding: const EdgeInsets.all(AtlasSpacing.sm2),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(name, style: AtlasText.body.copyWith(color: p.textPrimary, fontWeight: FontWeight.bold))),
                if (star) Icon(Icons.star, color: p.gold, size: 20),
              ]),
              Wrap(spacing: AtlasSpacing.sm, crossAxisAlignment: WrapCrossAlignment.center, children: [
                Text(score == null ? '—' : '$score', style: AtlasText.pageTitle.copyWith(color: p.textPrimary)),
                if (score != null) Text(l10n.creationModifier(_signed(abilityModifier(score))), style: AtlasText.body.copyWith(color: p.textSecondary)),
              ]),
              Text(
                base == null ? l10n.creationTapToAssign : (bonus > 0 ? l10n.creationScoreFrom(base!, bonus) : '$base'),
                style: AtlasText.subtitle.copyWith(color: p.textMuted),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  static String _signed(int n) => n >= 0 ? '+$n' : '$n';
}
