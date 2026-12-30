// SCHEDA — linguetta BORSA (disegno "inventario", 30/12/2026): filtri, tre riquadri (Monete, Peso,
// Valore), gli oggetti e "Aggiungi un oggetto". Toccando un riquadro si apre sotto il suo dettaglio:
// monete da cambiare (purse_section.dart), carico (load_section.dart) o come si conta il valore.
// Oltre il carico il dettaglio del peso, con l'avviso, è sempre aperto. Sul computer riquadri,
// dettaglio e pulsante stanno nella colonna di destra. Nessun calcolo qui.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/l10n/l10n_extension.dart';
import '../../../../../core/theme/atlas_palette.dart';
import '../../../../../core/theme/atlas_spacing.dart';
import '../../../../../core/theme/atlas_typography.dart';
import '../../../../../core/widgets/icons/atlas_icon.dart';
import '../../../../../rules/rules.dart';
import '../../../../settings/provider/regional_provider.dart';
import '../../../domain/character.dart';
import '../../../domain/character_scores.dart';
import '../../../domain/inventory_value.dart';
import '../../../domain/inventory_weight.dart';
import '../../../providers/character_providers.dart';
import '../../inventory/inventory_section.dart';
import '../load_section.dart';
import '../purse_section.dart';
import '../sheet_card.dart';
import '../sheet_frame.dart';
import '../sheet_segments.dart';
import '../sheet_tile.dart';

enum _Panel { coins, load, value }

/// Larghezza minima di un riquadro sul telefono: più stretti vanno uno sotto l'altro.
const double _tileMin = 84;

class BagTab extends ConsumerStatefulWidget {
  const BagTab({super.key, required this.character, required this.editable});

  final Character character;
  final bool editable;

  @override
  ConsumerState<BagTab> createState() => _BagTabState();
}

class _BagTabState extends ConsumerState<BagTab> {
  InventoryFilter _filter = InventoryFilter.all;
  _Panel? _open;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = context.atlas;
    final c = widget.character;
    final f = ref.watch(atlasFormatsProvider);
    final lookup = ref.watch(catalogLookupProvider);
    final wide = SheetFrame.isWide(context);

    final coins = totalCp(c.play.purse), items = itemsValueCp(c, lookup);
    String gold(int cp) => '${f.number(valueIn(Coin.gp, cp))} ${l10n.ruleCoinAbbr(Coin.gp.code)}';
    final strength = finalStrength(c.base);
    final load = totalLoadLb(c, lookup), capacity = carryCapacityLb(strength, size: c.base.size);
    final over = checkLoad(load, strength: strength, size: c.base.size) != null;

    Widget tile(_Panel panel, String icon, String label, String value, {String? small, Color? color}) => SheetTile(
          key: Key('bag-${panel.name}'),
          icon: AtlasIcon(icon, size: 22, color: color ?? p.gold),
          label: label,
          value: value,
          valueColor: color ?? p.gold,
          labelFirst: true,
          gold: _open == panel,
          small: wide ? small : null,
          spoken: '$label: $value',
          onTap: () => setState(() => _open = _open == panel ? null : panel),
        );
    final tiles = SheetTileRow(
      columns: wide ? 1 : 3,
      min: _tileMin,
      children: [
        tile(_Panel.coins, AtlasIcons.setCoinExchange, l10n.bagCoins, gold(coins), small: l10n.bagCoinsHint),
        tile(_Panel.load, AtlasIcons.setWeight, l10n.bagWeight, l10n.bagWeightValue(f.weight(load).split(RegExp(r'\s')).first, f.weight(capacity)), small: l10n.bagWeightHint, color: over ? p.warning : null),
        tile(_Panel.value, AtlasIcons.setAchievements, l10n.bagValue, gold(coins + items), small: l10n.bagValueHint),
      ],
    );
    final panels = [
      if (_open == _Panel.coins) PurseSection(character: c, editable: widget.editable),
      if (_open == _Panel.load || over) LoadSection(character: c),
      if (_open == _Panel.value)
        SheetCard(
          key: const Key('bag-value-detail'),
          child: Text(l10n.bagValueDetail(gold(coins), gold(items)), style: AtlasText.body.copyWith(color: p.textPrimary)),
        ),
    ];
    final filters = c.play.items.isEmpty
        ? null
        : SheetSegments(
            keyPrefix: 'bag-filter',
            options: [for (final x in InventoryFilter.values) (x.name, l10n.inventoryFilter(x.name))],
            selected: _filter.name,
            onChanged: (v) => setState(() => _filter = InventoryFilter.values.byName(v)),
          );
    // Senza oggetti il filtro non si vede: si torna a "Tutto".
    final list = InventorySection(character: c, editable: widget.editable, filter: filters == null ? InventoryFilter.all : _filter);
    final add = widget.editable ? AddItemButton(character: c) : null;
    final space = wide ? AtlasSpacing.md : AtlasSpacing.sm;
    Widget column(List<Widget> children) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (final (i, w) in children.indexed) ...[if (i > 0) SizedBox(height: space), w],
        ]);
    if (!wide) return column([?filters, tiles, ...panels, list, ?add]);
    return column([
      ?filters,
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(flex: 2, child: list),
        const SizedBox(width: AtlasSpacing.md),
        Expanded(child: column([tiles, ...panels, ?add])),
      ]),
    ]);
  }
}
