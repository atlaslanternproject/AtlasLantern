// PERSONAGGI — i dati di gioco di una riga dell'inventario (F5.1, 22/12/2026).
// Legge peso, capacità, cariche e luce dall'oggetto della Biblioteca, rispettando i campi
// cambiati a mano nell'istanza (EntryInstance.valueOf). Se l'oggetto non c'è più nel
// catalogo (o è nel pacchetto privato non disponibile) restituisce null: chi chiama lo
// segnala ("voce non più nel catalogo") e il resto dell'inventario funziona lo stesso.
// Nomi dei campi = quelli di tool/compendium/source/objects/*/dati.json.
// Solo Dart puro.
import '../../../compendium/domain/compendium_entry.dart';
import '../../../rules/rules.dart';
import 'inventory_item.dart';

/// Come trovare un oggetto della Biblioteca dal suo codice (OBJ012…).
typedef CatalogLookup = CompendiumEntry? Function(String id);

class ItemStats {
  const ItemStats({
    this.weightLb = 0,
    this.bundle = 1,
    this.capacityLb,
    this.maxCharges,
    this.recharge = Recharge.none,
    this.lightMinutes,
    this.consumable = false,
    this.healingDice,
  });

  /// Peso di UN pezzo, in libbre (a schermo kg o lb secondo le Impostazioni). Per gli
  /// oggetti venduti a confezioni (20 frecce = 1 libbra) è il peso diviso i pezzi.
  final double weightLb;

  /// Pezzi in una confezione del manuale (20 frecce); 1 per gli altri.
  final int bundle;

  /// Capacità se è un contenitore (REG032), altrimenti null.
  final double? capacityLb;

  /// Cariche massime (REG033), altrimenti null.
  final int? maxCharges;
  final Recharge recharge;

  /// Durata della luce in minuti (REG037), altrimenti null.
  final int? lightMinutes;

  /// Si consuma usandolo (REG034).
  final bool consumable;

  /// Dadi di guarigione mostrati quando lo usi (es. "2d4+2" della Pozione di guarigione,
  /// campo "healing" dei dati): l'app li MOSTRA, non li tira. Null se non cura.
  final String? healingDice;

  bool get isContainer => capacityLb != null;
}

/// Dati di gioco della riga [item]; null se l'oggetto non è nel catalogo.
ItemStats? statsOf(InventoryItem item, CatalogLookup lookup) {
  // Oggetto personale (F5.5b): solo il peso scritto dal giocatore.
  final personal = item.personal;
  if (personal != null) return ItemStats(weightLb: personal.weightLb);
  final original = lookup(item.ref);
  if (original == null) return null;
  Object? v(String path) => item.entry.valueOf(original, 'data.$path');
  num? n(String path) => v(path) is num ? v(path)! as num : null;
  final bundle = (n('quantity')?.toInt() ?? 1).clamp(1, 1000);
  return ItemStats(
    weightLb: (n('weightLb') ?? 0).toDouble() / bundle,
    bundle: bundle,
    capacityLb: n('capacityLb')?.toDouble(),
    maxCharges: n('charges')?.toInt(),
    recharge: _recharge(v('recharge')),
    lightMinutes: n('light.minutes')?.toInt(),
    consumable: v('consumable') == true,
    healingDice: v('healing') is String ? v('healing')! as String : null,
  );
}

// Nessun oggetto SRD di oggi ha "recharge": arriverà con gli oggetti magici.
Recharge _recharge(Object? raw) => switch (raw) {
      'shortRest' => Recharge.shortRest,
      'longRest' => Recharge.longRest,
      'dawn' => Recharge.dawn,
      _ => Recharge.none,
    };
