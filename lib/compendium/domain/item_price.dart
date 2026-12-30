// COMPENDIO — prezzo e peso degli OGGETTI (F4, 09/12/2026). Solo Dart puro.
// - moneta del prezzo: come nel manuale, la più grande che divide esattamente
//   (25 mo, 5 ma, 2 mr); il prezzo resta sempre salvato in monete di rame (data.priceCp);
// - cambio nelle altre monete (mr, ma, mo, mp; l'electrum si salta come nelle tabelle SRD);
// - fasce di prezzo e di peso per i filtri.
// Se una fascia sembra sbagliata: cambiare le soglie qui sotto.
import '../../rules/rules.dart';
import 'compendium_entry.dart';

/// Categorie degli oggetti, nell'ordine di filtri e raggruppamento (codici stabili =
/// data.category; i colori in core/theme/atlas_item_colors.dart hanno le stesse chiavi).
const List<String> itemCategoryCodes = ['container', 'light', 'consumable', 'focus', 'utility', 'camp'];

/// Tipi di voce che si mettono nell'inventario (23/12/2026): oggetti, strumenti, armi,
/// armature. UNICO elenco: filtri, ordine e "Aggiungi all'inventario" usano questo.
const List<String> inventoryTypes = ['item', 'tool', 'weapon', 'armor'];

bool isInventoryItem(CompendiumEntry e) => inventoryTypes.contains(e.type);

/// Categorie nel filtro e nell'ordine: quelle degli oggetti, poi dotazioni (24/12/2026),
/// strumenti, armi, armature (data.category = 'pack', 'tool', 'weapon', 'armor'; senza
/// colore di cornice).
const List<String> itemFilterCategories = [...itemCategoryCodes, packCategory, ...vehicleCategoryCodes, 'tool', 'weapon', 'armor'];

/// Cavalcature, finimenti e veicoli da tiro, navi (29/12/2026, SRD p. 100–101): oggetti che si
/// possiedono come gli altri (vanno nella borsa), senza colore di cornice.
const List<String> vehicleCategoryCodes = ['mount', 'vehicle', 'ship'];

/// Categoria delle dotazioni (OBJ029–035): data.contents = [{id, count}], il primo è il
/// contenitore in cui va tutto il resto ("Aggiungi all'inventario").
const String packCategory = 'pack';

bool isPack(CompendiumEntry e) => e.type == 'item' && e.data['category'] == packCategory;

/// Rarità degli oggetti magici, dalla più comune (codici stabili = data.rarity).
const List<String> itemRarityCodes = ['common', 'uncommon', 'rare', 'veryRare', 'legendary', 'artifact'];

/// Monete usate per prezzi e cambio, dalla più piccola alla più grande.
const List<Coin> priceCoins = [Coin.cp, Coin.sp, Coin.gp, Coin.pp];

/// Moneta in cui il manuale scrive il prezzo (mai il platino: le tabelle usano mo).
Coin priceCoin(int cp) => cp > 0 && cp % Coin.gp.valueCp == 0
    ? Coin.gp
    : cp > 0 && cp % Coin.sp.valueCp == 0
        ? Coin.sp
        : Coin.cp;

/// Valore di [cp] in [coin] (può avere decimali, es. 25 mo = 2,5 mp).
double priceIn(int cp, Coin coin) => cp / coin.valueCp;

/// Soglie delle fasce di prezzo, in monete di rame: fino a 1 mo, fino a 25 mo, oltre.
const int priceCheapMaxCp = 100;
const int priceMidMaxCp = 2500;

/// Soglie delle fasce di peso, in libbre: senza peso, fino a 2 lb, fino a 10 lb, oltre.
const double weightLightMaxLb = 2;
const double weightMidMaxLb = 10;

/// Fasce stabili (salvate nei filtri: non cambiare i nomi).
const List<String> priceBands = ['cheap', 'mid', 'costly'];
const List<String> weightBands = ['none', 'light', 'mid', 'heavy'];

String? priceBandOf(CompendiumEntry e) {
  final cp = (e.data['priceCp'] as num?)?.toInt();
  if (cp == null) return null;
  return cp <= priceCheapMaxCp ? 'cheap' : cp <= priceMidMaxCp ? 'mid' : 'costly';
}

String? weightBandOf(CompendiumEntry e) {
  final lb = (e.data['weightLb'] as num?)?.toDouble();
  if (lb == null) return null;
  return lb == 0 ? 'none' : lb <= weightLightMaxLb ? 'light' : lb <= weightMidMaxLb ? 'mid' : 'heavy';
}
