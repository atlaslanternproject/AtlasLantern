// COMPENDIO — filtri degli OGGETTI nella barra a icone (F4, 09/12/2026): Categoria,
// Rarità (solo se ci sono oggetti magici), Prezzo, Peso, Richiede sintonia, Consumabile.
// Si combinano con Fonte e tra loro. Stesso pulsante e stesso pop-up degli altri filtri
// (entry_filters_bar.dart, entry_filter_popup.dart); valori presi dai dati.
// Fasce di prezzo e peso: soglie in compendium/domain/item_price.dart.
// Talenti (24/12/2026): solo Categoria (Origini, Generale…), stesso filtro (data.category);
// solo dove non ci sono oggetti, così in Revisione non si confonde con quello degli oggetti.
import 'package:flutter/material.dart';
import '../../../features/settings/provider/regional_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../domain/compendium_entry.dart';
import '../../domain/entry_filters.dart';
import '../../domain/feat_categories.dart';
import '../../domain/item_price.dart';
import '../item_facts.dart';
import 'entry_filter_popup.dart';

typedef FilterButton = Widget Function(Key key, IconData icon, String label, bool on, VoidCallback tap);

List<Widget> itemFilterButtons(
  BuildContext context,
  AppLocalizations l10n,
  AtlasFormats formats,
  List<CompendiumEntry> all,
  EntryFilters f,
  ValueChanged<EntryFilters> onChanged,
  FilterButton button,
) {
  final items = all.where(isInventoryItem).toList();
  if (items.isEmpty) return _featButtons(context, l10n, all, f, onChanged, button);
  List<String> present(List<String> order, String? Function(CompendiumEntry) of) {
    final have = {for (final e in items) of(e)};
    return order.where(have.contains).toList();
  }

  final cats = present(itemFilterCategories, (e) => e.data['category'] as String?);
  final rarities = present(itemRarityCodes, (e) => e.data['rarity'] as String?);
  final prices = present(priceBands, priceBandOf);
  final weights = present(weightBands, weightBandOf);
  final mid = itemPriceText(l10n, priceMidMaxCp, formats.locale);
  String priceName(String b) => switch (b) {
    'cheap' => l10n.compUpTo(itemPriceText(l10n, priceCheapMaxCp, formats.locale)),
    'mid' => l10n.compUpTo(mid),
    _ => l10n.compOver(mid),
  };
  String weightName(String b) => switch (b) {
    'none' => l10n.compNoWeight,
    'light' => l10n.compUpTo(formats.weight(weightLightMaxLb)),
    'mid' => l10n.compUpTo(formats.weight(weightMidMaxLb)),
    _ => l10n.compOver(formats.weight(weightMidMaxLb)),
  };
  String yesNo(bool v) => v ? l10n.compYes : l10n.compNo;
  Widget pick<T extends Object>(String key, IconData icon, String title, List<T> values, T? current,
          String Function(T) name, EntryFilters Function(T?) set) =>
      button(
        Key('filter-$key'),
        icon,
        current == null ? title : (current is bool ? '$title: ${name(current)}' : name(current)),
        current != null,
        () => pickFilter<T>(context, title, values, current, name, (v) => onChanged(set(v))),
      );
  return [
    if (cats.length > 1)
      pick<String>('category', Icons.category_outlined, l10n.compItemCategoryLabel, cats, f.itemCategory,
          l10n.compItemCategory, (v) => f.copyWith(itemCategory: () => v)),
    if (rarities.isNotEmpty)
      pick<String>('rarity', Icons.diamond_outlined, l10n.compItemRarityLabel, rarities, f.rarity,
          l10n.compItemRarity, (v) => f.copyWith(rarity: () => v)),
    pick<String>('price', Icons.paid_outlined, l10n.compItemPrice, prices, f.priceBand, priceName,
        (v) => f.copyWith(priceBand: () => v)),
    pick<String>('weight', Icons.scale_outlined, l10n.compItemWeight, weights, f.weightBand, weightName,
        (v) => f.copyWith(weightBand: () => v)),
    pick<bool>('attunement', Icons.link, l10n.compItemAttunement, const [true, false], f.attunement, yesNo,
        (v) => f.copyWith(attunement: () => v)),
    pick<bool>('consumable', Icons.hourglass_bottom, l10n.compItemConsumable, const [true, false], f.consumable,
        yesNo, (v) => f.copyWith(consumable: () => v)),
  ];
}

// Filtro Categoria dei talenti: valori presi dai dati, nell'ordine dell'SRD.
List<Widget> _featButtons(BuildContext context, AppLocalizations l10n, List<CompendiumEntry> all, EntryFilters f,
    ValueChanged<EntryFilters> onChanged, FilterButton button) {
  final have = {for (final e in all) if (e.type == 'feat') e.data['category']};
  final cats = featCategories.where(have.contains).toList();
  if (cats.length < 2) return const [];
  final current = f.itemCategory;
  return [
    button(
      const Key('filter-category'),
      Icons.category_outlined,
      current == null ? l10n.compItemCategoryLabel : l10n.compFeatCategory(current),
      current != null,
      () => pickFilter<String>(context, l10n.compItemCategoryLabel, cats, current, l10n.compFeatCategory,
          (v) => onChanged(f.copyWith(itemCategory: () => v))),
    ),
  ];
}
