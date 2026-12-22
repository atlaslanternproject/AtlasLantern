// PERSONAGGI — da personaggio a dati salvabili e ritorno (F5.1, 22/12/2026).
// Forma del documento (players/{uid}/characters/{id}, da F5.2):
//   { schema: 1,
//     base: { name, strength, size },
//     play: { countCoinWeight, purse: { MON004: 12, … },
//             items: { <id>: { ref, refVersion, quantity, containerId?, chargesLeft?,
//                              lightMinutesLeft?, attuned?, identified?, hiddenByDm?,
//                              overrides?: [ {path, value, base} ], note?,
//                              personal?: { name, weightLb } } } } }   (F5.5b)
// Solo numeri, testi, sì/no, mappe e liste: va bene per Firestore e per un file JSON.
// LETTURA TOLLERANTE: un campo rovinato prende il valore normale e una riga illeggibile si
// salta, senza bloccare il resto (Q10). Le righe saltate non vengono mai cancellate dal
// server, perché si scrivono solo i campi cambiati (character_changes.dart).
// I campi cambiati a mano (overrides) sono una LISTA perché i loro percorsi contengono
// punti ("data.weightLb"), che Firestore leggerebbe come sotto-campi. Solo Dart puro.
import '../../../compendium/domain/entry_instance.dart';
import '../../../rules/rules.dart';
import 'character.dart';
import 'character_limits.dart';
import 'inventory_item.dart';
import 'item_ids.dart';
import 'personal_item.dart';

typedef Json = Map<String, Object?>;

Json encodeCharacter(Character c) => {
      'schema': characterSchema,
      'base': {'name': c.base.name, 'strength': c.base.strength, 'size': c.base.size.name},
      'play': encodePlay(c.play),
    };

Json encodePlay(PlayState p) => {
      'countCoinWeight': p.countCoinWeight,
      'purse': {for (final e in p.purse.entries) e.key.code: e.value},
      'items': {for (final e in p.items.entries) e.key: encodeItem(e.value)},
    };

Json encodeItem(InventoryItem i) => {
      'ref': i.ref,
      'refVersion': i.entry.refVersion,
      'quantity': i.quantity,
      if (i.containerId != null) 'containerId': i.containerId,
      if (i.chargesLeft != null) 'chargesLeft': i.chargesLeft,
      if (i.lightMinutesLeft != null) 'lightMinutesLeft': i.lightMinutesLeft,
      if (i.attuned) 'attuned': true,
      if (i.identity.identified) 'identified': true,
      if (i.identity.hiddenByDm) 'hiddenByDm': true,
      if (i.entry.overrides.isNotEmpty)
        'overrides': [
          for (final e in i.entry.overrides.entries)
            {'path': e.key, 'value': e.value, 'base': i.entry.baseValues[e.key]},
        ],
      if (i.entry.note != null) 'note': i.entry.note,
      if (i.personal case final p?) 'personal': {'name': p.name, 'weightLb': p.weightLb},
    };

/// Il documento è stato scritto da una versione dell'app più nuova di questa.
bool isNewerSchema(Json data) => _int(data['schema'], 1) > characterSchema;

Character decodeCharacter(String id, Json data) {
  final base = _map(data['base']);
  final play = _map(data['play']);
  final strength = _int(base['strength'], defaultStrength);
  return Character(
    id: id,
    base: CharacterBase(
      name: _str(base['name']) ?? '',
      strength: isValidAbilityScore(strength) ? strength : defaultStrength,
      size: CreatureSize.values.where((s) => s.name == base['size']).firstOrNull ?? CreatureSize.medium,
    ),
    play: PlayState(
      countCoinWeight: play['countCoinWeight'] == true,
      purse: Map.unmodifiable({
        for (final e in _map(play['purse']).entries)
          if (Coin.byCode(e.key) != null && _int(e.value, 0) > 0)
            Coin.byCode(e.key)!: _int(e.value, 0).clamp(0, maxCoinsPerType),
      }),
      items: Map.unmodifiable({
        for (final e in _map(play['items']).entries)
          if (isValidItemId(e.key) && decodeItem(_map(e.value)) != null) e.key: decodeItem(_map(e.value))!,
      }),
    ),
  );
}

/// Una riga; null se manca il riferimento all'oggetto o se i pezzi sono finiti (0 o meno:
/// due dispositivi senza rete hanno usato gli stessi pezzi). La riga si salta e
/// character_repair.dart la toglie dal server.
InventoryItem? decodeItem(Json m) {
  final ref = _str(m['ref']);
  if (ref == null || ref.isEmpty) return null;
  final quantity = _int(m['quantity'], 1);
  if (quantity <= 0) return null;
  final overrides = <String, Object?>{};
  final baseValues = <String, Object?>{};
  for (final o in (m['overrides'] is List ? m['overrides'] as List : const [])) {
    final path = _str(_map(o)['path']);
    if (path == null) continue;
    overrides[path] = _map(o)['value'];
    baseValues[path] = _map(o)['base'];
  }
  final p = _map(m['personal']);
  final w = p['weightLb'];
  final personal = ref == personalItemRef
      ? PersonalItem(name: _str(p['name']) ?? '', weightLb: w is num && w.isFinite && w >= 0 ? w.toDouble() : 0)
      : null;
  final charges = m['chargesLeft'];
  final light = m['lightMinutesLeft'];
  return InventoryItem(
    entry: EntryInstance(
      ref: ref,
      refVersion: _int(m['refVersion'], 0),
      overrides: overrides,
      baseValues: baseValues,
      note: _str(m['note']),
    ),
    quantity: quantity.clamp(1, maxItemQuantity),
    containerId: _str(m['containerId']),
    chargesLeft: charges is num && charges >= 0 ? charges.toInt() : null,
    lightMinutesLeft: light is num && light >= 0 ? light.toInt() : null,
    attuned: m['attuned'] == true,
    identity: ItemIdentity(identified: m['identified'] == true, hiddenByDm: m['hiddenByDm'] == true),
    personal: personal,
  );
}

Json _map(Object? v) => v is Map ? {for (final e in v.entries) '${e.key}': e.value} : const {};
String? _str(Object? v) => v is String ? v : null;
int _int(Object? v, int fallback) => v is num && v.isFinite ? v.toInt() : fallback;
