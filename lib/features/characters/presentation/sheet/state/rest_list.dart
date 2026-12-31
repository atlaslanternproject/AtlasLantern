// SCHEDA, STATO DI GIOCO — "Ripristina" nella pagina Riposo (31/12/2026): una riga con la spunta per ogni
// cosa che torna davvero; se è già tutto pieno lo dice.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/theme/atlas_typography.dart';
import '../../../domain/character.dart';
import '../../../domain/item_effects.dart';
import '../../../domain/state/sheet_state.dart';
import '../../../domain/state/state_rest.dart';
import '../../../providers/sheet_providers.dart';
import '../sheet_card.dart';
import 'slots_card.dart';
import 'use_names.dart';

class RestList extends ConsumerWidget {
  const RestList({super.key, required this.before, required this.view, required this.plan, required this.long});

  final Character before;
  final SheetState view;
  final RestPlan plan;
  final bool long;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n, p = context.atlas, catalog = ref.watch(sheetCatalogProvider);
    final items = rechargeableCount(before, plan.after), max = view.hp?.max;
    final rows = <(String, String, String)>[
      if (plan.hp) ('hp', l10n.playHp, max == null ? '' : l10n.playRestAll('$max')),
      if (plan.hitDice.isNotEmpty) ('dice', l10n.playHitDice, l10n.playRestAll([for (final d in plan.hitDice) '${d.max}d${d.die}'].join(', '))),
      if (plan.slots.isNotEmpty) ('slots', l10n.sheetSlots, [for (final g in plan.slots) '${slotLabel(context, g)} (${g.max})'].join(', ')),
      if (plan.uses.isNotEmpty) ('uses', l10n.playUses, [for (final u in plan.uses) '${useName(context, catalog, u)} (+${u.back(long: long)})'].join(', ')),
      if (items > 0) ('items', l10n.playRestItems, l10n.restDone(items)),
      if (plan.exhaustion) ('exhaustion', catalog.byId['CND007']?.displayName(Localizations.localeOf(context).languageCode) ?? '', l10n.playRestExhaustion),
      if (plan.inspiration) ('inspiration', l10n.playInspiration, l10n.playRestInspiration),
      if (plan.temp || plan.concentration) ('ends', l10n.playRestEnds, [if (plan.temp) l10n.playTemp, if (plan.concentration) l10n.playConcentrationTitle].join(', ')),
    ];
    return SheetCard(
      title: l10n.playRestRestores,
      icon: Icon(long ? Icons.bedtime_outlined : Icons.local_cafe_outlined),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (rows.isEmpty) Text(l10n.playRestNothing, key: const Key('rest-nothing'), style: AtlasText.body.copyWith(color: p.textSecondary, height: 1.2)),
        for (final (i, (id, title, detail)) in rows.indexed) ...[
          if (i > 0) Divider(color: p.border),
          Row(key: Key('rest-row-$id'), children: [
            Icon(id == 'ends' ? Icons.remove : Icons.check, color: id == 'ends' ? p.textMuted : p.success),
            const SizedBox(width: AtlasSpacing.sm2),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: AtlasText.body.copyWith(color: p.textPrimary, fontWeight: FontWeight.bold, height: 1.2)),
                if (detail.isNotEmpty) Text(detail, style: AtlasText.subtitle.copyWith(color: p.textSecondary, height: 1.2)),
              ]),
            ),
          ]),
        ],
      ]),
    );
  }
}
