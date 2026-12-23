// Aiuti comuni ai test dei personaggi (F5.1, 22/12/2026).
// - catalogo: gli oggetti VERI del pacchetto assets/compendium/objects_srd.json, così se
//   cambiano i nomi dei campi (weightLb, capacityLb, charges…) i test se ne accorgono;
// - un "server finto" (applyFields dell'app, come Firestore update()):
//   serve a provare cosa succede con due dispositivi.
import 'dart:math';

import 'package:atlaslantern_flutter/compendium/domain/compendium_entry.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_undo.dart';
import 'package:atlaslantern_flutter/features/characters/domain/item_stats.dart';

import '../rules/fondamenta_helpers.dart';

final Map<String, CompendiumEntry> _catalog = {
  for (final e in packEntries('objects_srd.json', 'item')) e.id: e,
};

CompendiumEntry? lookup(String id) => _catalog[id];
const CatalogLookup catalog = lookup;

CompendiumEntry obj(String id) => _catalog[id]!;

// Codici degli oggetti usati nei test (dati in tool/compendium/source/objects/).
const backpack = 'OBJ094'; // zaino: 5 lb, porta 30 lb
const pouch = 'OBJ014'; // borsa: 1 lb, porta 6 lb
const torch = 'OBJ090'; // torcia: 1 lb, 60 minuti
const healersKit = 'OBJ012'; // borsa del guaritore: 3 lb, 10 usi
const potion = 'OBJ072'; // pozione di guarigione: 0,5 lb, consumabile
const arrows = 'OBJ058'; // frecce: confezione da 20 = 1 lb

/// Personaggio di prova (Forza 10, Media → porta 150 lb).
Character hero({int strength = 10}) =>
    Character(id: 'c1', base: CharacterBase(name: 'Prova', strength: strength));

/// Generatore casuale ripetibile per gli identificativi.
Random seeded([int seed = 1]) => Random(seed);

/// Il "server finto": applica i campi come Firestore update() (stesso codice dell'app).
Map<String, Object?> applyChanges(Map<String, Object?> doc, Map<String, Object?> changes) =>
    applyFields(doc, changes);
