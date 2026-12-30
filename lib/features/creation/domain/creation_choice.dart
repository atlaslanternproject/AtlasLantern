// CREAZIONE — una SCELTA dei dieci passi e una cosa GIÀ OTTENUTA, uguali per tutti (30/12/2026).
// - [CreationChoice]: quante e fra quali codici, in quale passo, da quale fonte. Le costruisce
//   creation_choices.dart leggendo i dati di classe, background, specie e talenti.
// - [CreationGrant]: competenza, lingua, incantesimo o talento che il personaggio ha già, con la
//   provenienza ("dal background"). [slot] = la scelta che lo dà; null = arriva da solo.
// Solo Dart puro.
import 'creation_steps.dart';

enum ChoiceKind { option, skill, tool, skillOrTool, language, expertise, weapon, feat, spellList, ability, cantrip, spell }

enum GrantKind { skill, tool, language, cantrip, spell, feat, spellList }

/// Provenienza mostrata accanto a una voce già ottenuta (testo: creationFrom).
enum GrantSource { classe, background, specie, talento, privilegio, lingue, tutti }

class CreationChoice {
  const CreationChoice({
    required this.id,
    required this.step,
    required this.source,
    required this.kind,
    required this.count,
    required this.from,
    this.title = const {},
    this.optionNames = const {},
  });

  /// Dove sta nella bozza (CreationDraft.picks).
  final String id;
  final CreationStep step;
  final GrantSource source;
  final ChoiceKind kind;
  final int count;
  final List<String> from;

  /// Nome di ciò che la dà (privilegio, opzione o talento), per lingua.
  final Map<String, String> title;

  /// Nomi delle opzioni che non sono voci del compendio (es. Protettore), per codice e lingua.
  final Map<String, Map<String, String>> optionNames;

  /// Che cosa si ottiene scegliendo [code] (null = niente che si possa avere due volte).
  GrantKind? grantKind(String code) => switch (kind) {
        ChoiceKind.skill => GrantKind.skill,
        ChoiceKind.tool => GrantKind.tool,
        ChoiceKind.skillOrTool => code.startsWith('ABL') ? GrantKind.skill : GrantKind.tool,
        ChoiceKind.language => GrantKind.language,
        ChoiceKind.cantrip => GrantKind.cantrip,
        ChoiceKind.spell => GrantKind.spell,
        ChoiceKind.feat => GrantKind.feat,
        ChoiceKind.spellList => GrantKind.spellList,
        ChoiceKind.option || ChoiceKind.expertise || ChoiceKind.weapon || ChoiceKind.ability => null,
      };
}

class CreationGrant {
  const CreationGrant(this.kind, this.id, this.source, this.step, {this.slot});

  final GrantKind kind;
  final String id;
  final GrantSource source;
  final CreationStep step;
  final String? slot;
}

/// Una scelta da rifare: [by] = da dove arriva già la stessa cosa; null = non è più ammessa
/// (es. Maestria in un'abilità che non si ha più).
class CreationProblem {
  const CreationProblem(this.choice, this.id, {this.by});

  final CreationChoice choice;
  final String id;
  final CreationGrant? by;
}
