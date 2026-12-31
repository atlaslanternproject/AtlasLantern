// PERSONAGGI — una riga dell'inventario (F5.5; nel suo file dal 30/12/2026, disegno "inventario"):
// icona, nome × quantità e sotto peso, contenuto di un contenitore e avvisi. Il tocco apre il
// pop-up con quantità, Usa, Sposta e Togli (item_actions_popup.dart). Gli oggetti personali hanno
// la scritta "Oggetto personale" e l'icona generica.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_layout.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/widgets/icons/atlas_icon.dart';
import '../../../../core/widgets/icons/item_icon.dart';
import '../../../../rules/rules.dart';
import '../../../settings/provider/regional_provider.dart';
import '../../domain/character.dart';
import '../../domain/inventory_uses.dart';
import '../../domain/inventory_item.dart';
import '../../domain/inventory_weight.dart';
import '../../domain/item_stats.dart';
import '../../domain/worn_items.dart';
import '../../providers/character_providers.dart';
import 'item_actions_popup.dart';
import 'item_label.dart';
import 'item_use_actions.dart';

class InventoryItemRow extends ConsumerWidget {
  const InventoryItemRow({super.key, required this.character, required this.id, required this.item, required this.editable, this.arrow = true});

  final Character character;
  final String id;
  final InventoryItem item;
  final bool editable;

  /// Freccia a destra; false per lo zaino, che ha già il comando per chiuderlo.
  final bool arrow;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final p = context.atlas;
    final f = ref.watch(atlasFormatsProvider);
    final lookup = ref.watch(catalogLookupProvider);
    final stats = statsOf(item, lookup);
    final name = itemLabel(l10n, item, lookup, Localizations.localeOf(context).languageCode);
    final cap = stats?.capacityLb;
    final contents = cap == null ? 0.0 : contentsWeightLb(character, id, lookup);
    final muted = AtlasText.subtitle.copyWith(color: p.textMuted);
    // Come nel disegno: pozioni con "Usa", armature con la CA, armi con i dadi.
    final usable = editable && item.personal == null && stats?.healingDice != null;
    final data = item.personal == null ? lookup(item.ref)?.data : null;
    final value = switch (data) {
      {'acBase': final num ac} => '${l10n.creationNumber('ac')} $ac',
      {'acBonus': final num ac} => '${l10n.creationNumber('ac')} ${signed(ac.toInt())}',
      {'attackKind': _, 'damage': {'dice': final String dice}} => dice,
      _ => null,
    };
    return InkWell(
      key: Key('inventory-row-$id'),
      onTap: () => showItemActions(context, ref, character, id, editable: editable),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AtlasLayout.minTouchTarget),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AtlasSpacing.xs),
          child: Row(children: [
            if (item.personal != null)
              AtlasIcon(AtlasIcons.setPersonalItem, size: 32, color: p.primary, semanticLabel: name)
            else
              ItemIcon(itemId: item.ref, size: 32, semanticLabel: name),
            const SizedBox(width: AtlasSpacing.sm),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(item.quantity == 1 ? name : '$name ${l10n.inventoryRowQuantity(item.quantity)}',
                    style: AtlasText.body.copyWith(color: p.textPrimary, fontWeight: FontWeight.bold, height: 1.2)),
                if (item.personal != null) Text(l10n.personalItemLabel, style: AtlasText.subtitle.copyWith(color: p.gold)),
                if (isWorn(item)) Text(l10n.itemWorn(wearKind(item, lookup)?.name ?? 'armor'), key: Key('inventory-worn-$id'), style: AtlasText.subtitle.copyWith(color: p.gold)),
                if (stats?.healingDice case final dice?) Text(l10n.inventoryHealing(dice), style: muted),
                if (stats != null && stats.weightLb > 0) Text(f.weight(rowWeightLb(item, lookup)), style: muted),
                if (cap != null) Text(l10n.inventoryContents(f.weight(contents), f.weight(cap)), style: muted),
                if (cap != null && contents > cap)
                  Text(l10n.inventoryContainerFull, key: Key('inventory-full-$id'), style: AtlasText.subtitle.copyWith(color: p.warning)),
                if (stats == null) Text(l10n.inventoryMissingHelp, style: muted),
              ]),
            ),
            if (usable)
              FilledButton(
                key: Key('inventory-use-$id'),
                style: FilledButton.styleFrom(minimumSize: const Size.square(AtlasLayout.minTouchTarget), backgroundColor: p.gold, foregroundColor: p.readableOn(p.gold)),
                onPressed: () => useItemNow(context, ref, character, id, (c) => consumeOne(c, id), name),
                child: Text(l10n.compItemUseConsume),
              )
            else if (value != null)
              Text(value, key: Key('inventory-value-$id'), style: AtlasText.body.copyWith(color: p.primary, fontWeight: FontWeight.bold, height: 1.2)),
            if (arrow && !usable) Icon(Icons.chevron_right, color: p.textMuted),
          ]),
        ),
      ),
    );
  }
}
