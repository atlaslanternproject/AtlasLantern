// PERSONAGGI — come è costruito il personaggio (schema 2, 26/12/2026): specie, background,
// lingue, classi con le loro scelte, talenti, incantesimi, equipaggiamento iniziale e
// correzioni a mano. Forma e limiti: docs/decisioni/SCHEMA-PERSONAGGIO-2.md.
// Tutto per CODICE del compendio (nessun testo copiato) e tutto facoltativo: un campo
// assente = "non ancora scelto". Lettura e scrittura: character_build_codec.dart.
// Solo Dart puro.

/// Da dove arriva un talento.
enum FeatSource { species, background, classFeature, other }

/// Specie scelta: [option] = discendenza, lignaggio o retaggio; [spellAbility] = AST per gli
/// incantesimi della specie; [skill] = abilità di Pluriabilità (Umano).
class SpeciesPick {
  const SpeciesPick(this.id, {this.option, this.spellAbility, this.skill});
  final String id;
  final String? option;
  final String? spellAbility;
  final String? skill;
}

/// Background scelto: aumenti (+2/+1 o +1/+1/+1, REG054) e strumento se a scelta.
class BackgroundPick {
  const BackgroundPick(this.id, {this.increase = const {}, this.tool});
  final String id;
  final Map<String, int> increase;
  final String? tool;
}

/// Una classe: livello, sottoclasse, competenze, punti ferita presi a ogni livello (REG065)
/// e scelte salvate (chiave da choiceKey di class_choice.dart → codici).
class ClassPick {
  const ClassPick(this.id, {this.level = 1, this.subclass, this.skills = const [], this.hp = const [], this.choices = const {}});
  final String id;
  final int level;
  final String? subclass;
  final List<String> skills;
  final List<int> hp;
  final Map<String, List<String>> choices;
}

/// Un talento: da dove arriva, a che livello del personaggio e le sue scelte (es. gli
/// aumenti del talento Aumento dei punteggi: {"abilities": ["AST001", "AST001"]}).
class FeatPick {
  const FeatPick(this.id, {this.source = FeatSource.other, this.level = 1, this.choices = const {}});
  final String id;
  final FeatSource source;
  final int level;
  final Map<String, List<String>> choices;
}

/// Trucchetti e incantesimi scelti; [book] = libro degli incantesimi (Mago).
class SpellPicks {
  const SpellPicks({this.cantrips = const [], this.prepared = const [], this.book = const []});
  final List<String> cantrips;
  final List<String> prepared;
  final List<String> book;

  bool get isEmpty => cantrips.isEmpty && prepared.isEmpty && book.isEmpty;
}

/// Una correzione a mano: [path] nel personaggio base, valore nuovo e valore calcolato.
class BaseOverride {
  const BaseOverride(this.path, this.value, {this.base});
  final String path;
  final Object? value;
  final Object? base;
}

/// Tutto ciò che è stato scelto costruendo il personaggio (oltre a nome, taglia e punteggi).
class CharacterBuild {
  const CharacterBuild({
    this.abilityMethod,
    this.species,
    this.background,
    this.languages = const [],
    this.classes = const [],
    this.feats = const [],
    this.spells = const SpellPicks(),
    this.classEquipment,
    this.backgroundEquipment,
    this.overrides = const [],
  });

  /// "standard" | "pointBuy" | "rolled" | "manual" (come sono stati scelti i punteggi).
  final String? abilityMethod;
  final SpeciesPick? species;
  final BackgroundPick? background;

  /// Lingue delle origini (quelle delle classi stanno nelle scelte della classe).
  final List<String> languages;
  final List<ClassPick> classes;
  final List<FeatPick> feats;
  final SpellPicks spells;

  /// Opzione dell'equipaggiamento iniziale scelta: "a", "b" o "c".
  final String? classEquipment;
  final String? backgroundEquipment;
  final List<BaseOverride> overrides;

  /// Livello del personaggio (somma dei livelli di classe; 0 = nessuna classe).
  int get level => classes.fold(0, (n, c) => n + c.level);

  /// Cambia solo classi, talenti e incantesimi: il resto non si tocca dopo la creazione.
  CharacterBuild copyWith({List<ClassPick>? classes, List<FeatPick>? feats, SpellPicks? spells}) => CharacterBuild(
        abilityMethod: abilityMethod,
        species: species,
        background: background,
        languages: languages,
        classes: classes ?? this.classes,
        feats: feats ?? this.feats,
        spells: spells ?? this.spells,
        classEquipment: classEquipment,
        backgroundEquipment: backgroundEquipment,
        overrides: overrides,
      );
}

/// Metodi ammessi per i punteggi.
const Set<String> abilityMethods = {'standard', 'pointBuy', 'rolled', 'manual'};
