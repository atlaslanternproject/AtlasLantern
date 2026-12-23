// PERSONAGGI — lo "scheletro" del personaggio (F5.1, 22/12/2026, decisione del proprietario).
// Due parti separate, già pensate per le campagne (v2):
// - CharacterBase: chi è il personaggio (oggi nome, Forza, taglia; poi specie, classi…).
// - PlayState: lo stato di gioco (borsa, inventario, interruttore del peso delle monete).
// Oggi il personaggio base contiene anche il suo stato di gioco. In futuro ogni campagna
// avrà un'ISTANZA separata (campaigns/{cid}/characters/{id}) = riferimento al base +
// campi cambiati + il SUO PlayState: per questo PlayState non sa nulla del personaggio
// base e si potrà spostare così com'è. L'istanza NON si costruisce ora.
// Solo Dart puro.
import '../../../rules/rules.dart';
import 'inventory_item.dart';

/// Versione della forma dei dati: sale quando cambia il modo di salvarli
/// (character_codec.dart sa leggere le versioni vecchie).
const int characterSchema = 1;

/// Forza di un personaggio nuovo (punteggio medio).
const int defaultStrength = 10;

class CharacterBase {
  const CharacterBase({
    required this.name,
    this.strength = defaultStrength,
    this.size = CreatureSize.medium,
  });

  final String name;

  /// Punteggio di Forza (1–30, REG001): serve al carico (REG031).
  final int strength;

  /// Taglia: cambia il carico (REG031).
  final CreatureSize size;

  CharacterBase copyWith({String? name, int? strength, CreatureSize? size}) => CharacterBase(
        name: name ?? this.name,
        strength: strength ?? this.strength,
        size: size ?? this.size,
      );
}

class PlayState {
  const PlayState({
    this.purse = const {},
    this.items = const {},
    this.countCoinWeight = false,
  });

  /// Monete per tipo (mancante = 0).
  final Map<Coin, int> purse;

  /// Righe dell'inventario per identificativo (item_ids.dart). Una mappa e non una
  /// lista: così due dispositivi possono cambiare righe diverse senza pestarsi.
  final Map<String, InventoryItem> items;

  /// Il peso delle monete conta nel carico (REG030). Spento all'inizio; in futuro lo
  /// deciderà il DM nella campagna.
  final bool countCoinWeight;

  int coins(Coin c) => purse[c] ?? 0;

  PlayState copyWith({
    Map<Coin, int>? purse,
    Map<String, InventoryItem>? items,
    bool? countCoinWeight,
  }) =>
      PlayState(
        purse: purse ?? this.purse,
        items: items ?? this.items,
        countCoinWeight: countCoinWeight ?? this.countCoinWeight,
      );
}

class Character {
  const Character({required this.id, required this.base, this.play = const PlayState()});

  /// Identificativo del documento (lo sceglie Firestore alla creazione).
  final String id;
  final CharacterBase base;
  final PlayState play;

  Character copyWith({CharacterBase? base, PlayState? play}) =>
      Character(id: id, base: base ?? this.base, play: play ?? this.play);

  /// Stesso personaggio con le righe dell'inventario sostituite.
  Character withItems(Map<String, InventoryItem> items) =>
      copyWith(play: play.copyWith(items: Map.unmodifiable(items)));
}
