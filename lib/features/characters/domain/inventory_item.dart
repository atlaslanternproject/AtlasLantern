// PERSONAGGI — una riga dell'inventario (F5.1, 22/12/2026).
// È un'ISTANZA di un oggetto della Biblioteca: riferimento all'originale (OBJ012…) con la
// versione vista, più lo stato di questa copia (quantità, contenitore, cariche, luce).
// L'originale non si modifica mai (CLAUDE.md, regola 6): prezzo, peso, capacità e cariche
// massime si leggono dal catalogo, o dai campi cambiati a mano nell'istanza.
// Sintonia e "non identificato": solo il dato, niente a schermo per ora (decisione del
// 22/12/2026). "Oggetto personale" (F5.5b): [personal] non è null e il riferimento è
// personalItemRef (personal_item.dart): nome e peso scritti dal giocatore.
// Solo Dart puro.
import '../../../compendium/domain/entry_instance.dart';
import '../../../rules/rules.dart';
import 'personal_item.dart';

class InventoryItem {
  const InventoryItem({
    required this.entry,
    this.quantity = 1,
    this.containerId,
    this.chargesLeft,
    this.lightMinutesLeft,
    this.attuned = false,
    this.worn,
    this.identity = const ItemIdentity(),
    this.personal,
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

  /// Indossata o impugnata (worn_items.dart); null = mai detto: la CA si calcola come prima.
  final bool? worn;

  /// Identificato / nascosto dal DM (solo dato per ora, REG036).
  final ItemIdentity identity;

  /// Nome e peso di un "Oggetto personale"; null per gli oggetti della Biblioteca.
  final PersonalItem? personal;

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
    bool? worn,
    ItemIdentity? identity,
    PersonalItem? personal,
  }) =>
      InventoryItem(
        entry: entry ?? this.entry,
        quantity: quantity ?? this.quantity,
        containerId: identical(containerId, _keep) ? this.containerId : containerId as String?,
        chargesLeft: identical(chargesLeft, _keep) ? this.chargesLeft : chargesLeft as int?,
        lightMinutesLeft:
            identical(lightMinutesLeft, _keep) ? this.lightMinutesLeft : lightMinutesLeft as int?,
        attuned: attuned ?? this.attuned,
        worn: worn ?? this.worn,
        identity: identity ?? this.identity,
        personal: personal ?? this.personal,
      );
}
