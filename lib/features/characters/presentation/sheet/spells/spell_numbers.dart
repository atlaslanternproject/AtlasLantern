// SCHEDA, MAGIA — i riquadri con i numeri (disegno "scheda-magia", 30/12/2026):
// - [SpellSlotsCard]: slot TOTALI per livello della classe, un esagono per slot; la Magia del patto
//   dice che torna con un riposo breve. Gli slot già usati non si salvano ancora: non si fingono;
// - [SpellCastingTiles]: "CD 13, +5" e di chi è; il tocco apre "Perché questo numero?".
import 'package:flutter/material.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_layout.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_radius.dart';
import '../../../../../core/theme/atlas_slot_colors.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/theme/atlas_typography.dart';
import '../../../../../rules/rules.dart';
import '../../../domain/sheet/sheet_casting.dart';
import '../sheet_card.dart';
import '../sheet_why.dart';
import 'spell_labels.dart';

class SpellSlotsCard extends StatelessWidget {
  const SpellSlotsCard({super.key, required this.slots, required this.labels});

  final SheetSlots slots;
  final SpellLabels labels;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    final style = AtlasText.body.copyWith(color: p.textPrimary, fontWeight: FontWeight.w600, height: 1.2);
    return SheetCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(slots.pact ? l10n.sheetSlotsPact : l10n.sheetSlots, style: style),
        const SizedBox(height: AtlasSpacing.xs),
        Wrap(spacing: AtlasSpacing.md, runSpacing: AtlasSpacing.xs, children: [
          for (final (i, n) in slots.counts.indexed)
            if (n > 0)
              Semantics(
                key: Key('sheet-slots-${i + 1}'),
                label: l10n.sheetSlotsSpoken(n, i + 1),
                excludeSemantics: true,
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(l10n.sheetSpellLevelShort(i + 1), style: AtlasText.body.copyWith(color: p.textSecondary, height: 1.2)),
                  const SizedBox(width: AtlasSpacing.xs),
                  for (var k = 0; k < n; k++) Icon(Icons.hexagon, size: 22, color: slots.pact ? pactSlotColor(light: Theme.of(context).brightness == Brightness.light) : p.primary),
                ]),
              ),
        ]),
        const SizedBox(height: AtlasSpacing.xs),
        Text(l10n.sheetSlotsHint(slots.pact ? 'pact' : 'other'), style: AtlasText.subtitle.copyWith(color: p.textSecondary, height: 1.2)),
      ]),
    );
  }
}

class SpellCastingTiles extends StatelessWidget {
  const SpellCastingTiles({super.key, required this.castings, required this.labels, required this.why});

  final List<SheetCasting> castings;
  final SpellLabels labels;
  final SheetWhy why;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    Widget half(String id, String text, VoidCallback onTap) => Expanded(
          child: InkWell(
            key: Key(id),
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AtlasLayout.minTouchTarget),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(text, style: AtlasText.optionTitle.copyWith(color: p.textPrimary)),
                ),
              ),
            ),
          ),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final c in castings)
        Padding(
          padding: EdgeInsets.only(top: c == castings.first ? 0 : AtlasSpacing.sm),
          child: Material(
            color: p.surface,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AtlasRadius.md), side: BorderSide(color: p.border)),
            clipBehavior: Clip.antiAlias,
            child: Column(children: [
              Row(children: [
                half('sheet-dc-${c.ability.code}', l10n.sheetSpellDc(c.dc.value),
                    () => why.open('dc', name: l10n.sheetSpellDcName, value: c.dc, note: l10n.sheetSpellDcNote, plainFirst: true)),
                half('sheet-attack-${c.ability.code}', l10n.sheetSpellAttack(signed(c.attack.value)),
                    () => why.open('attack', name: l10n.sheetSpellAttackName, value: c.attack, note: l10n.sheetSpellAttackNote)),
              ]),
              Padding(
                padding: const EdgeInsets.fromLTRB(AtlasSpacing.sm, 0, AtlasSpacing.sm, AtlasSpacing.sm),
                child: Text(
                  l10n.sheetSpellAbility(l10n.ruleAbilityName(c.ability.code), {for (final s in c.sources) labels.nameOf(s)}.where((n) => n.isNotEmpty).join(', ')),
                  textAlign: TextAlign.center,
                  style: AtlasText.subtitle.copyWith(color: p.textSecondary, height: 1.2),
                ),
              ),
            ]),
          ),
        ),
    ]);
  }
}
