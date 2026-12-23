// PERSONAGGI — sezione "Inventario" della scheda (F5.5, 22/12/2026).
// Le righe ad albero (inventory_tree.dart): ogni contenitore con il suo contenuto rientrato,
// "Contenuto: 3 kg di 15 kg" e l'avviso se è troppo pieno (REG032, solo avviso). Tocco su
// una riga = pop-up con quantità, Sposta, Togli, Apri nella Biblioteca
// (item_actions_popup.dart). "Aggiungi dalla Biblioteca" apre la sezione Oggetti;
// "Aggiungi oggetto personale" (F5.5b) apre personal_item_popup.dart. Le righe personali
// hanno la scritta "Oggetto personale" e un'icona generica (manca quella del proprietario:
// docs/audit/ICONE.md).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/app_routes.dart';
import '../../../../compendium/domain/compendium_category.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_layout.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/widgets/icons/item_icon.dart';
import '../../../settings/provider/regional_provider.dart';
import '../../domain/character.dart';
import '../../domain/inventory_tree.dart';
import '../../domain/inventory_weight.dart';
import '../../domain/item_stats.dart';
import '../../providers/character_providers.dart';
import '../sheet/sheet_section.dart';
import 'item_actions_popup.dart';
import 'item_label.dart';
import 'personal_item_popup.dart';
import '../../../../core/widgets/icons/atlas_icon.dart';

/// Rientro di ogni livello dentro un contenitore (se troppo: cambiare qui).
const double _indent = AtlasSpacing.lg;

class InventorySection extends ConsumerWidget {
  const InventorySection({super.key, required this.character, required this.editable});

  final Character character;
  final bool editable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final p = context.atlas;
    final f = ref.watch(atlasFormatsProvider);
    final lookup = ref.watch(catalogLookupProvider);
    final lang = Localizations.localeOf(context).languageCode;
    final rows = inventoryRows(character, (i) => itemLabel(l10n, i, lookup, lang));
    final muted = AtlasText.subtitle.copyWith(color: p.textMuted);

    Widget row(InventoryRow r) {
      final stats = statsOf(r.item, lookup);
      final name = itemLabel(l10n, r.item, lookup, lang);
      final cap = stats?.capacityLb;
      final contents = cap == null ? 0.0 : contentsWeightLb(character, r.id, lookup);
      final details = [
        l10n.inventoryRowQuantity(r.item.quantity),
        if (stats != null && stats.weightLb > 0) f.weight(rowWeightLb(r.item, lookup)),
      ].join(' · ');
      return Padding(
        padding: EdgeInsets.only(left: _indent * r.depth),
        child: InkWell(
          key: Key('inventory-row-${r.id}'),
          onTap: () => showItemActions(context, ref, character, r.id, editable: editable),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AtlasLayout.minTouchTarget),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AtlasSpacing.xs),
              child: Row(children: [
                if (r.item.personal != null)
                  AtlasIcon(AtlasIcons.setPersonalItem, size: 32, color: p.primary, semanticLabel: name)
                else
                  ItemIcon(itemId: r.item.ref, size: 32, semanticLabel: name),
                const SizedBox(width: AtlasSpacing.sm),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(name, style: AtlasText.body.copyWith(color: p.textPrimary)),
                    if (r.item.personal != null)
                      Text(l10n.personalItemLabel, style: AtlasText.subtitle.copyWith(color: p.gold)),
                    Text(details, style: muted),
                    if (cap != null) Text(l10n.inventoryContents(f.weight(contents), f.weight(cap)), style: muted),
                    if (cap != null && contents > cap)
                      Text(l10n.inventoryContainerFull,
                          key: Key('inventory-full-${r.id}'), style: AtlasText.subtitle.copyWith(color: p.warning)),
                    if (stats == null) Text(l10n.inventoryMissingHelp, style: muted),
                  ]),
                ),
                Icon(Icons.chevron_right, color: p.textMuted),
              ]),
            ),
          ),
        ),
      );
    }

    return SheetSection(
      icon: const AtlasIcon(AtlasIcons.setInventory),
      title: l10n.inventoryTitle,
      children: [
        if (rows.isEmpty) Text(l10n.inventoryEmpty, style: AtlasText.body.copyWith(color: p.textSecondary)),
        for (final r in rows) row(r),
        if (editable) ...[
          const SizedBox(height: AtlasSpacing.sm),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              key: const Key('inventory-add-library'),
              onPressed: () => context.push(AppRoutes.compendiumCategory(CompendiumCategory.items.name)),
              icon: const AtlasIcon(AtlasIcons.navCompendium),
              label: Text(l10n.inventoryAddFromLibrary),
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              key: const Key('inventory-add-personal'),
              onPressed: () => showPersonalItemForm(context, character),
              icon: const AtlasIcon(AtlasIcons.setAddItem),
              label: Text(l10n.personalItemAdd),
            ),
          ),
        ],
      ],
    );
  }
}
