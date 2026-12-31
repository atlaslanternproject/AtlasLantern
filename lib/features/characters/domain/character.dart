// PERSONAGGI — lo "scheletro" del personaggio (F5.1, 22/12/2026, decisione del proprietario).
// Due parti separate, già pensate per le campagne (v2):
// - CharacterBase: chi è il personaggio: nome, taglia, i 6 punteggi di partenza e (schema 2,
//   26/12/2026) come è costruito (character_build.dart: specie, background, classi…).
// - PlayState: lo stato di gioco (borsa, inventario, interruttore del peso delle monete).
// Oggi il personaggio base contiene anche il suo stato di gioco. In futuro ogni campagna
// avrà un'ISTANZA separata (campaigns/{cid}/characters/{id}) = riferimento al base +
// campi cambiati + il SUO PlayState: per questo PlayState non sa nulla del personaggio
// base e si potrà spostare così com'è. L'istanza NON si costruisce ora.
// Solo Dart puro.
import '../../../rules/rules.dart';
import 'character_build.dart';
import 'game_state.dart';
import 'inventory_item.dart';

export 'character_build.dart';
export 'game_state.dart';

/// Versione della forma dei dati: sale quando cambia il modo di salvarli
/// (character_codec.dart sa leggere le versioni vecchie). Schema 2 (26/12/2026): i 6
/// punteggi e la costruzione del personaggio (docs/decisioni/SCHEMA-PERSONAGGIO-2.md).
const int characterSchema = 2;

/// Punteggio di una caratteristica di un personaggio nuovo (punteggio medio).
const int defaultAbilityScore = 10;

/// Forza di un personaggio nuovo (punteggio medio).
const int defaultStrength = defaultAbilityScore;

class CharacterBase {
  /// [abilities] = i 6 punteggi; se manca, Forza = [strength] e le altre 10 (come lo schema 1).
  const CharacterBase({
    required this.name,
    int strength = defaultStrength,
    this.size = CreatureSize.medium,
    Map<Ast, int>? abilities,
    this.build = const CharacterBuild(),
    this.story = const {},
  })  : _givenStrength = strength,
        _givenAbilities = abilities;

  final String name;
  final int _givenStrength;
  final Map<Ast, int>? _givenAbilities;

  /// Taglia: cambia il carico (REG031).
  final CreatureSize size;

  /// Specie, background, classi, talenti… (schema 2).
  final CharacterBuild build;

  /// Aspetto, carattere e storia scritti dal giocatore (campi: storyLimits in character_story.dart).
  final Map<String, String> story;

  /// I 6 punteggi DI PARTENZA (1–30, REG001), prima dei bonus di background e talenti.
  Map<Ast, int> get abilities => {
        for (final a in Ast.values) a: _givenAbilities?[a] ?? (_givenAbilities == null && a == Ast.str ? _givenStrength : defaultAbilityScore),
      };

  /// Punteggio di Forza: serve al carico (REG031).
  int get strength => abilities[Ast.str]!;

  CharacterBase copyWith({String? name, int? strength, CreatureSize? size, Map<Ast, int>? abilities, CharacterBuild? build, Map<String, String>? story}) => CharacterBase(
        name: name ?? this.name,
        size: size ?? this.size,
        abilities: {...this.abilities, ...?abilities, Ast.str: ?strength},
        build: build ?? this.build,
        story: story ?? this.story,
      );
}

class PlayState {
  const PlayState({
    this.purse = const {},
    this.items = const {},
    this.countCoinWeight = false,
    this.state = const GameState(),
  });

  /// Monete per tipo (mancante = 0).
  final Map<Coin, int> purse;

  /// Righe dell'inventario per identificativo (item_ids.dart). Una mappa e non una
  /// lista: così due dispositivi possono cambiare righe diverse senza pestarsi.
  final Map<String, InventoryItem> items;

  /// Il peso delle monete conta nel carico (REG030). Spento all'inizio; in futuro lo
  /// deciderà il DM nella campagna.
  final bool countCoinWeight;

  /// Punti ferita persi, slot spesi, condizioni… (game_state.dart).
  final GameState state;

  int coins(Coin c) => purse[c] ?? 0;

  PlayState copyWith({
    Map<Coin, int>? purse,
    Map<String, InventoryItem>? items,
    bool? countCoinWeight,
    GameState? state,
  }) =>
      PlayState(
        purse: purse ?? this.purse,
        items: items ?? this.items,
        countCoinWeight: countCoinWeight ?? this.countCoinWeight,
        state: state ?? this.state,
      );
}

class Character {
  const Character({required this.id, required this.base, this.play = const PlayState(), this.storedSchema = characterSchema});

  /// Identificativo del documento (lo sceglie Firestore alla creazione).
  final String id;
  final CharacterBase base;
  final PlayState play;

  /// Schema con cui è salvato sul server: 1 = da portare allo schema 2 alla prima modifica
  /// (character_changes.dart scrive allora schema e base insieme).
  final int storedSchema;

  Character copyWith({CharacterBase? base, PlayState? play}) =>
      Character(id: id, base: base ?? this.base, play: play ?? this.play, storedSchema: storedSchema);

  /// Stesso personaggio con le righe dell'inventario sostituite.
  Character withItems(Map<String, InventoryItem> items) =>
      copyWith(play: play.copyWith(items: Map.unmodifiable(items)));

  /// Stesso personaggio con un altro stato di gioco.
  Character withState(GameState state) => copyWith(play: play.copyWith(state: state));
}
