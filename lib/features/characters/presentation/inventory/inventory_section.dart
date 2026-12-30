// PERSONAGGI — gli oggetti nella linguetta Borsa (F5.5, 22/12/2026; a riquadri dal 30/12/2026,
// disegno "inventario"): un riquadro "Addosso" e uno per ogni contenitore, che si chiude con la
// freccia; dentro, le righe ad albero (inventory_tree.dart, inventory_row.dart). [filter] sceglie
// cosa mostrare. "Aggiungi un oggetto" ([AddItemButton]) chiede da dove: Biblioteca o oggetto
// personale. "Equipaggiato" e "Missione" dei disegni non ci sono: nessun dato lo dice.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/app_routes.dart';
import '../../../../compendium/domain/compendium_category.dart';
import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/atlas_layout.dart';
import '../../../../core/theme/atlas_palette.dart';
import '../../../../core/theme/atlas_radius.dart';
import '../../../../core/theme/atlas_spacing.dart';
import '../../../../core/theme/atlas_typography.dart';
import '../../../../core/widgets/feedback/atlas_popup.dart';
import '../../../../core/widgets/icons/atlas_icon.dart';
import '../../domain/character.dart';
import '../../domain/inventory_tree.dart';
import '../../domain/item_stats.dart';
import '../../providers/character_providers.dart';
import '../sheet/overview/checks_section.dart' show sheetButton;
import '../sheet/sheet_card.dart';
import 'inventory_row.dart';
import 'item_label.dart';
import 'personal_item_popup.dart';

/// Rientro di un contenitore dentro un altro (se troppo: cambiare qui).
const double _indent = AtlasSpacing.lg;

/// Cosa mostrare: i nomi sono anche quelli delle traduzioni (inventoryFilter).
enum InventoryFilter { all, person, consumables, containers }

class InventorySection extends ConsumerStatefulWidget {
  const InventorySection({super.key, required this.character, required this.editable, this.filter = InventoryFilter.all});

  final Character character;
  final bool editable;
  final InventoryFilter filter;

  @override
  ConsumerState<InventorySection> createState() => _InventorySectionState();
}

class _InventorySectionState extends ConsumerState<InventorySection> {
  /// Contenitori chiusi (all'inizio tutti aperti).
  final Set<String> _closed = {};

  Widget _row(InventoryRow r, {int depth = 0, bool arrow = true}) => Padding(
        padding: EdgeInsets.only(left: _indent * depth),
        child: InventoryItemRow(character: widget.character, id: r.id, item: r.item, editable: widget.editable, arrow: arrow),
      );

  List<Widget> _divided(List<Widget> rows) => [
        for (final (i, w) in rows.indexed) ...[if (i > 0) Divider(height: 1, color: context.atlas.border), w],
      ];

  Widget _list(String title, String icon, List<InventoryRow> rows) =>
      SheetCard(title: title, icon: AtlasIcon(icon), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: _divided([for (final r in rows) _row(r)])));

  Widget _box(InventoryRow box, List<InventoryRow> inside) {
    final open = !_closed.contains(box.id);
    final l10n = context.l10n;
    return SheetCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(child: _row(box, arrow: inside.isEmpty)),
          if (inside.isNotEmpty)
            IconButton(
              key: Key('inventory-fold-${box.id}'),
              tooltip: open ? l10n.inventoryClose : l10n.inventoryOpen,
              constraints: const BoxConstraints(minWidth: AtlasLayout.minTouchTarget, minHeight: AtlasLayout.minTouchTarget),
              icon: Icon(open ? Icons.expand_less : Icons.expand_more, color: context.atlas.textMuted),
              onPressed: () => setState(() => open ? _closed.add(box.id) : _closed.remove(box.id)),
            ),
        ]),
        if (open && inside.isNotEmpty) ...[Divider(height: 1, color: context.atlas.border), ..._divided([for (final r in inside) _row(r, depth: r.depth - 1)])],
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lookup = ref.watch(catalogLookupProvider);
    final lang = Localizations.localeOf(context).languageCode;
    final rows = inventoryRows(widget.character, (i) => itemLabel(l10n, i, lookup, lang));
    final person = <InventoryRow>[];
    final boxes = <(InventoryRow, List<InventoryRow>)>[];
    for (final r in rows) {
      if (r.depth > 0 && boxes.isNotEmpty) {
        boxes.last.$2.add(r);
      } else if (statsOf(r.item, lookup)?.isContainer == true || rows.any((x) => x.item.containerId == r.id)) {
        boxes.add((r, []));
      } else {
        person.add(r);
      }
    }
    final f = widget.filter;
    final used = [for (final r in rows) if (statsOf(r.item, lookup)?.consumable == true) r];
    final all = f == InventoryFilter.all;
    final cards = [
      if ((all || f == InventoryFilter.person) && person.isNotEmpty) _list(l10n.inventoryOnPerson, AtlasIcons.navCharacters, person),
      if (f == InventoryFilter.consumables && used.isNotEmpty) _list(l10n.inventoryFilter(f.name), AtlasIcons.setInventory, used),
      if (all || f == InventoryFilter.containers) for (final (box, inside) in boxes) _box(box, inside),
    ];
    if (cards.isEmpty) {
      return SheetCard(
        child: Text(rows.isEmpty ? l10n.inventoryEmpty : l10n.inventoryFilterEmpty, style: AtlasText.body.copyWith(color: context.atlas.textSecondary)),
      );
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final (i, w) in cards.indexed) ...[if (i > 0) const SizedBox(height: AtlasSpacing.sm), w],
    ]);
  }
}

/// Pulsante oro "Aggiungi un oggetto": poi si sceglie da dove.
class AddItemButton extends StatelessWidget {
  const AddItemButton({super.key, required this.character});

  final Character character;

  Future<void> _ask(BuildContext context) async {
    final library = await showAtlasPopup<bool>(context, (popup) {
      final l10n = popup.l10n;
      return AtlasPopup(
        title: l10n.inventoryAddItem,
        content: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          sheetButton(popup, key: const Key('inventory-add-library'), text: l10n.inventoryAddFromLibrary, icon: const AtlasIcon(AtlasIcons.navCompendium), onPressed: () => Navigator.pop(popup, true)),
          const SizedBox(height: AtlasSpacing.sm),
          sheetButton(popup, key: const Key('inventory-add-personal'), text: l10n.personalItemAdd, icon: const AtlasIcon(AtlasIcons.setAddItem), onPressed: () => Navigator.pop(popup, false)),
        ]),
        actions: [TextButton(onPressed: () => Navigator.pop(popup), child: Text(l10n.compClose))],
      );
    });
    if (library == null || !context.mounted) return;
    library ? context.push(AppRoutes.compendiumCategory(CompendiumCategory.items.name)) : showPersonalItemForm(context, character);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.atlas;
    return FilledButton.icon(
      key: const Key('inventory-add'),
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(AtlasLayout.minTouchTarget),
        backgroundColor: p.gold,
        foregroundColor: p.readableOn(p.gold),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AtlasRadius.md)),
      ),
      onPressed: () => _ask(context),
      icon: const AtlasIcon(AtlasIcons.setPlus),
      // Lo stile sta sul testo: così resta il carattere del tema.
      label: Text(context.l10n.inventoryAddItem, textAlign: TextAlign.center, style: AtlasText.body.copyWith(color: p.readableOn(p.gold), fontWeight: FontWeight.bold, height: 1.2)),
    );
  }
}
