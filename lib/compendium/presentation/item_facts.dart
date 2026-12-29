// COMPENDIO — dati di un OGGETTO come righe "etichetta: valore" (F4, 09/12/2026):
// categoria, rarità (solo magici), prezzo nella moneta del manuale e cambio nelle altre,
// peso (kg o lb da AtlasFormats; "—" se non pesa), quantità, capacità, luce (durata,
// luce intensa e fioca), usi, consumabile, sintonia, classi che lo usano come focus.
// Usato da entry_facts.dart; il prezzo breve anche dalle carte (entry_labels.dart).
// Prezzo, cambio e peso (priceWeightFacts) sono UNICI anche per strumenti, armi e
// armature (equipment_facts.dart, 23/12/2026). Cavalcature e navi (29/12/2026): vehicle_facts.dart.
import '../../features/settings/provider/regional_provider.dart';
import '../../core/format/atlas_formats.dart';
import '../../l10n/app_localizations.dart';
import '../domain/compendium_entry.dart';
import '../domain/item_price.dart';
import 'vehicle_facts.dart';

/// Prezzo come nel manuale, es. "25 mo", "5 ma", "1.000 mo".
String itemPriceText(AppLocalizations l10n, int cp, String locale) {
  final coin = priceCoin(cp);
  return '${formatNumber(priceIn(cp, coin), locale: locale)} ${l10n.ruleCoinAbbr(coin.code)}';
}

/// Cambio nelle altre monete, es. "250 ma · 2.500 mr · 2,5 mp".
String itemExchangeText(AppLocalizations l10n, int cp, AtlasFormats f) {
  final main = priceCoin(cp);
  return [
    for (final c in priceCoins.reversed)
      if (c != main && priceIn(cp, c) >= 0.01) '${f.number(priceIn(cp, c))} ${l10n.ruleCoinAbbr(c.code)}',
  ].join(' · ');
}

String _time(AppLocalizations l10n, int minutes) =>
    minutes % 60 == 0 ? l10n.compItemHours(minutes ~/ 60) : l10n.compItemMinutes(minutes);

/// Righe di prezzo, cambio e peso (uguali per ogni voce che va nell'inventario).
List<(String, String)> priceWeightFacts(AppLocalizations l10n, CompendiumEntry e, AtlasFormats f) {
  final d = e.data;
  final cp = (d['priceCp'] as num?)?.toInt() ?? 0;
  final lb = (d['weightLb'] as num?)?.toDouble() ?? 0;
  final weight = lb == 0 ? '—' : f.weight(lb);
  return [
    (l10n.compItemPrice, cp == 0 ? '—' : itemPriceText(l10n, cp, f.locale)),
    if (cp > 0) (l10n.compItemExchange, itemExchangeText(l10n, cp, f)),
    (l10n.compItemWeight, d['weightNote'] == 'full' ? l10n.compItemWeightFull(weight) : weight),
  ];
}

List<(String, String)> itemFacts(AppLocalizations l10n, CompendiumEntry e, AtlasFormats f) {
  final d = e.data;
  final light = d['light'] as Map?;
  final yes = l10n.compYes, no = l10n.compNo;
  return [
    (l10n.compItemCategoryLabel, l10n.compItemCategory('${d['category']}')),
    if (d['rarity'] is String) (l10n.compItemRarityLabel, l10n.compItemRarity(d['rarity'] as String)),
    ...priceWeightFacts(l10n, e, f),
    if (d['quantity'] is num) (l10n.compItemQuantity, '${d['quantity']}'),
    if (d['capacityLb'] is num) (l10n.compItemCapacity, f.weight((d['capacityLb'] as num).toDouble())),
    ...vehicleFacts(l10n, d, f),
    if (light != null) ...[
      (l10n.compDuration, _time(l10n, (light['minutes'] as num).toInt())),
      (
        l10n.compItemLight,
        (light['shape'] == 'cone' ? l10n.compItemLightCone : l10n.compItemLightRadius)(
          f.length((light['brightFt'] as num).toDouble()),
          f.length((light['dimFt'] as num).toDouble()),
        ),
      ),
    ],
    if (d['charges'] is num) (l10n.compItemUses, '${d['charges']}'),
    if (d['focusFor'] is List)
      (l10n.compItemFocusFor, (d['focusFor'] as List).map((c) => l10n.compClassName('$c')).join(', ')),
    (l10n.compItemConsumable, d['consumable'] == true ? yes : no),
    (l10n.compItemAttunement, d['attunement'] == true ? yes : no),
  ];
}
