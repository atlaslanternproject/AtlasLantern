// PERSONAGGI — una riga dell'inventario (F5.1, 22/12/2026).
// È un'ISTANZA di un oggetto della Biblioteca: riferimento all'originale (OBJ012…) con la
// versione vista, più lo stato di questa copia (quantità, contenitore, cariche, luce).
// L'originale non si modifica mai (CLAUDE.md, regola 6): prezzo, peso, capacità e cariche
// massime si leggono dal catalogo, o dai campi cambiati a mano nell'istanza.
// Sintonia e "non identificato": solo il dato, niente a schermo per ora (decisione del
// 22/12/2026). Gli "Oggetti personali" (nome, peso, quantità scritti dal giocatore)
// arrivano in un passo separato dopo F5.5: si aggiungeranno qui come secondo tipo di riga.
// Solo Dart puro.
import '../../../compendium/domain/entry_instance.dart';
import '../../../rules/rules.dart';

class InventoryItem {
  const InventoryItem({
    required this.entry,
    this.quantity = 1,
    this.containerId,
    this.chargesLeft,
    this.lightMinutesLeft,
    this.attuned = false,
    this.identity = const ItemIdentity(),
  });

  /// Riferimento all'oggetto della Biblioteca (+ eventuali campi cambiati a mano).
  final EntryInstance entry;

  /// Quanti pezzi in questa riga (minimo 1: a 0 la riga si toglie).
  final int quantity;

  /// Identificativo della riga del contenitore in cui sta; null = addosso.
  final String? containerId;

  /// Cariche rimaste; null = piene (o l'oggetto non ne ha).
  final int? chargesLeft;

  /// Minuti di luce rimasti; null = spenta.
  final int? lightMinutesLeft;

  /// In sintonia (solo dato per ora, REG035).
  final bool attuned;

  /// Identificato / nascosto dal DM (solo dato per ora, REG036).
  final ItemIdentity identity;

  String get ref => entry.ref;

  // Sentinella per copyWith: distingue "lascia com'è" da "metti null".
  static const Object _keep = Object();

  InventoryItem copyWith({
    EntryInstance? entry,
    int? quantity,
    Object? containerId = _keep,
    Object? chargesLeft = _keep,
    Object? lightMinutesLeft = _keep,
    bool? attuned,
    ItemIdentity? identity,
  }) =>
      InventoryItem(
        entry: entry ?? this.entry,
        quantity: quantity ?? this.quantity,
        containerId: identical(containerId, _keep) ? this.containerId : containerId as String?,
        chargesLeft: identical(chargesLeft, _keep) ? this.chargesLeft : chargesLeft as int?,
        lightMinutesLeft:
            identical(lightMinutesLeft, _keep) ? this.lightMinutesLeft : lightMinutesLeft as int?,
        attuned: attuned ?? this.attuned,
        identity: identity ?? this.identity,
      );
}
