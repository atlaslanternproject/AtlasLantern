// PERSONAGGI — da personaggio a dati salvabili e ritorno (F5.1, 22/12/2026).
// Forma del documento (players/{uid}/characters/{id}, da F5.2):
//   { schema: 2,
//     base: { name, size, abilities: { AST001: 10, … AST006 }, …costruzione (character_build_codec.dart),
//             story?: { age, appearance, alignment… } (character_story.dart, 30/12/2026) },
//     (schema 1, fino al 26/12/2026: base: { name, strength, size }: si legge ancora, vedi decodeCharacter)
//     play: { countCoinWeight, purse: { MON004: 12, … },
//             items: { <id>: { ref, refVersion, quantity, containerId?, chargesLeft?,
//                              lightMinutesLeft?, attuned?, identified?, hiddenByDm?,
//                              overrides?: [ {path, value, base} ], note?,
//                              personal?: { name, weightLb } } },   (F5.5b)
//             state?: { damage?, temp?, slots?… } } }   (game_state.dart, 31/12/2026)
// Solo numeri, testi, sì/no, mappe e liste: va bene per Firestore e per un file JSON.
// LETTURA TOLLERANTE: un campo rovinato prende il valore normale e una riga illeggibile si
// salta, senza bloccare il resto (Q10). Le righe saltate non vengono mai cancellate dal
// server, perché si scrivono solo i campi cambiati (character_changes.dart).
// I campi cambiati a mano (overrides) sono una LISTA perché i loro percorsi contengono
// punti ("data.weightLb"), che Firestore leggerebbe come sotto-campi. Solo Dart puro.
import '../../../compendium/domain/entry_instance.dart';
import '../../../rules/rules.dart';
import 'character.dart';
import 'character_build_codec.dart';
import 'character_limits.dart';
import 'character_story.dart';
import 'inventory_item.dart';
import 'item_ids.dart';
import 'personal_item.dart';

typedef Json = Map<String, Object?>;

Json encodeCharacter(Character c) => {
      'schema': characterSchema,
      'base': encodeBase(c.base),
      'play': encodePlay(c.play),
    };

/// Il personaggio base in schema 2: nome, taglia, i 6 punteggi e la costruzione.
Json encodeBase(CharacterBase b) => {
      'name': b.name,
      'size': b.size.name,
      'abilities': {for (final e in b.abilities.entries) e.key.code: e.value},
      ...encodeBuild(b.build),
      'story': ?encodeStory(b.story),
    };

Json encodePlay(PlayState p) => {
      'countCoinWeight': p.countCoinWeight,
      'purse': {for (final e in p.purse.entries) e.key.code: e.value},
      'items': {for (final e in p.items.entries) e.key: encodeItem(e.value)},
      'state': ?encodeState(p.state),
    };

Json encodeItem(InventoryItem i) => {
      'ref': i.ref,
      'refVersion': i.entry.refVersion,
      'quantity': i.quantity,
      if (i.containerId != null) 'containerId': i.containerId,
      if (i.chargesLeft != null) 'chargesLeft': i.chargesLeft,
      if (i.lightMinutesLeft != null) 'lightMinutesLeft': i.lightMinutesLeft,
      if (i.attuned) 'attuned': true,
      if (i.worn != null) 'worn': i.worn,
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

/// Legge schema 1 e 2. Schema 1 (26/12/2026, punto 9): portato allo schema 2 SOLO in memoria
/// (Forza = quella salvata, le altre 5 = 10; nome, taglia, borsa e inventario identici);
/// [Character.storedSchema] resta 1 finché la prima modifica non scrive lo schema 2.
Character decodeCharacter(String id, Json data) {
  final base = _map(data['base']);
  final play = _map(data['play']);
  final stored = _int(data['schema'], 1) >= 2 ? 2 : 1;
  final strength = _int(base['strength'], defaultStrength);
  final scores = _map(base['abilities']);
  int score(Ast a) {
    final v = _int(scores[a.code], defaultAbilityScore);
    return isValidAbilityScore(v) ? v : defaultAbilityScore;
  }

  return Character(
    id: id,
    storedSchema: stored,
    base: CharacterBase(
      name: _str(base['name']) ?? '',
      size: CreatureSize.values.where((s) => s.name == base['size']).firstOrNull ?? CreatureSize.medium,
      abilities: stored == 1
          ? {Ast.str: isValidAbilityScore(strength) ? strength : defaultStrength}
          : {for (final a in Ast.values) a: score(a)},
      build: stored == 1 ? const CharacterBuild() : decodeBuild(base),
      story: stored == 1 ? const {} : decodeStory(base['story']),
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
      state: decodeState(play['state']),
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
    worn: m['worn'] is bool ? m['worn'] as bool : null,
    identity: ItemIdentity(identified: m['identified'] == true, hiddenByDm: m['hiddenByDm'] == true),
    personal: personal,
  );
}

Json _map(Object? v) => v is Map ? {for (final e in v.entries) '${e.key}': e.value} : const {};
String? _str(Object? v) => v is String ? v : null;
int _int(Object? v, int fallback) => v is num && v.isFinite ? v.toInt() : fallback;
