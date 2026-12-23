// PERSONAGGI — nome a schermo di una riga dell'inventario (F5.5, 22/12/2026): il nome
// dell'oggetto della Biblioteca nella lingua scelta; se non c'è più nel catalogo,
// "Oggetto non più nella Biblioteca (OBJ012)". "Oggetto personale" (F5.5b): il nome
// scritto dal giocatore.
import '../../../../l10n/app_localizations.dart';
import '../../domain/inventory_item.dart';
import '../../domain/item_stats.dart';

String itemLabel(AppLocalizations l10n, InventoryItem item, CatalogLookup lookup, String lang) {
  final personal = item.personal;
  if (personal != null) return personal.name.isEmpty ? l10n.personalItemLabel : personal.name;
  return lookup(item.ref)?.displayName(lang) ?? l10n.inventoryMissing(item.ref);
}
