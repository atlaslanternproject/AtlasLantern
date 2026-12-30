// CREAZIONE — l'inventario di partenza (30/12/2026): le voci dei due pacchetti scelti (REG070,
// REG055) entrano con le funzioni dell'inventario che ci sono già.
// - una dotazione porta il suo contenitore e dentro il contenuto (pack_actions.dart);
// - le munizioni vanno nel loro contenitore (data.storage: frecce → faretra), se il pacchetto lo
//   dà; una faretra per confezione. Altrimenti restano addosso;
// - un oggetto che nei dati ha solo il nome (Libro degli incantesimi) diventa un "Oggetto
//   personale" con il suo peso, così non si perde;
// - le monete d'oro di classe e background si sommano nella borsa. Solo Dart puro.
import 'dart:math';
import '../../../rules/rules.dart';
import '../../characters/domain/character.dart';
import '../../characters/domain/inventory_actions.dart';
import '../../characters/domain/pack_actions.dart';
import '../../characters/domain/personal_item.dart';
import '../../characters/domain/purse_actions.dart';
import 'creation_equipment.dart';
import 'creation_numbers.dart';
import 'creation_view.dart';

/// Monete d'oro di partenza (classe + background).
int startingGold(CreationView v) =>
    (v.cls == null || v.draft.classEquipment == null ? 0 : classEquipmentGp(v.cls!.data, v.draft.classEquipment!)) +
    (v.background == null || v.draft.bgEquipment == null ? 0 : backgroundEquipmentGp(v.background!, v.draft.bgEquipment!));

Character withStartingEquipment(Character c, CreationView v, {required String lang, Random? random}) {
  final catalog = v.catalog.byId;
  final lines = startingLines(v) ?? const <EquipmentLine>[];
  // I contenitori delle munizioni del pacchetto: una riga ciascuno.
  final storages = {for (final l in lines) if (catalog[l.id]?.data['storage'] case final String s) s};
  bool isAmmo(EquipmentLine l) => catalog[l.id]?.data['storage'] is String;
  var out = c;
  for (final l in lines.where((l) => !isAmmo(l))) {
    final e = catalog[l.id];
    if (e == null) {
      final name = l.name[lang] ?? l.name['en'] ?? l.id;
      if (name != null) out = addPersonalItem(out, PersonalItem(name: name, weightLb: l.weightLb), quantity: l.count, random: random);
    } else if (e.data['category'] == 'pack') {
      out = addPackFromCatalog(out, e, (id) => catalog[id], quantity: l.count, random: random);
    } else if (storages.contains(e.id)) {
      for (var i = 0; i < l.count; i++) {
        out = addFromCatalog(out, e, quantity: 1, newRow: true, random: random);
      }
    } else {
      out = addFromCatalog(out, e, quantity: l.count, random: random);
    }
  }
  for (final l in lines.where(isAmmo)) {
    final e = catalog[l.id]!;
    final used = {for (final i in out.play.items.values) i.containerId};
    final free = out.play.items.entries.where((r) => r.value.ref == e.data['storage'] && !used.contains(r.key)).firstOrNull?.key;
    out = addFromCatalog(out, e, quantity: l.count, containerId: free, random: random);
  }
  final gold = startingGold(v);
  return gold == 0 ? out : addCoins(out, Coin.gp, gold);
}
