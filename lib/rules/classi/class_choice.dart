// CLASSI — scelte dei privilegi di classi e sottoclassi (26/12/2026, separate da class_data.dart).
// Schema di un elemento di `choices` (controlli in class_check.dart):
//   feature, level                 privilegio e livello da cui si sceglie
//   count | countColumn | countByLevel   quante (numero, colonna della tabella, {livello: quante in tutto});
//                                  per le scelte a ogni uso = quanti effetti insieme
//   change   "never" | "levelUp" | "longRest" | "shortRest" | "perUse"   quando si può cambiare
//            (permanente, salendo di livello nella classe, dopo un riposo lungo, dopo un riposo
//            breve o lungo, si sceglie a ogni uso: non si salva sul personaggio)
//   pool?    privilegio a ogni uso di cui si condivide il limite (Colpi subdoli → Colpo astuto)
//   featCategory?  un talento di quella categoria (es. "fightingStyle")
//   pick?    cosa si sceglie quando non c'è un elenco: expertise | skill | language | weaponMastery |
//            spell | beastForm | damageType
//   from?    codici tra cui scegliere (ABL, DMG, WPM; per gli incantesimi le liste di classe CLS)
//   spellLevel?  livello degli incantesimi da scegliere (Arcano mistico, Maestria negli incantesimi)
//   options  [{code, name: {it, en}, prerequisite?, repeatable?}]   elenco (vuoto con featCategory o pick)
// Fonte delle regole su quando si cambia: testo SRD 5.2.1 di ogni privilegio.
// Test: test/rules/classi/class_choice_test.dart. Solo Dart puro.

/// Quando si può cambiare una scelta.
enum ChoiceChange { never, levelUp, longRest, shortRest, perUse }

/// Cosa si sceglie nelle scelte senza elenco di opzioni.
const Set<String> choicePicks = {'expertise', 'skill', 'language', 'weaponMastery', 'spell', 'beastForm', 'damageType'};

Map<String, String> _names(Object? n) => {for (final MapEntry(:key, :value) in (n! as Map).entries) '$key': '$value'};

/// Un'opzione di una scelta (es. Protettore dell'Ordine divino).
class ClassOption {
  const ClassOption(this.code, this.name, {this.prerequisite, this.repeatable = false});
  final String code;
  final Map<String, String> name;

  /// Prerequisito come nei dati (livello, privilegio, altra opzione…), null se non c'è.
  final Map<String, Object?>? prerequisite;

  /// Si può scegliere più volte (es. Deflagrazione agonizzante, ogni volta con un trucchetto diverso).
  final bool repeatable;
}

/// Una scelta di un privilegio: [count] opzioni a scelta tra [options] dal livello [level].
class ClassChoice {
  const ClassChoice(this.feature, this.level, this.count, this.options,
      {this.featCategory,
      this.countColumn,
      this.countByLevel = const {},
      this.change = ChoiceChange.never,
      this.pool,
      this.pick,
      this.from = const [],
      this.spellLevel});
  final String feature;
  final int level;
  final int count;
  final List<ClassOption> options;

  /// Categoria di talenti tra cui scegliere (es. "fightingStyle"), null se le opzioni sono elencate.
  final String? featCategory;

  /// Colonna della tabella che dice quante opzioni si hanno (es. "invocations"), o null.
  final String? countColumn;

  /// Quante opzioni in tutto da un livello in poi (es. Metamagia {2: 2, 10: 4, 17: 6}); vuoto = [count].
  final Map<int, int> countByLevel;

  /// Quando si può cambiare (vedi [ChoiceChange]).
  final ChoiceChange change;

  /// Privilegio a ogni uso di cui questa scelta condivide il limite di effetti, o null.
  final String? pool;

  /// Cosa si sceglie senza elenco (vedi [choicePicks]), o null.
  final String? pick;

  /// Codici tra cui scegliere (abilità, tipi di danno, padronanze, liste di incantesimi).
  final List<String> from;

  /// Livello degli incantesimi da scegliere, o null.
  final int? spellLevel;

  /// Si salva sul personaggio (la creazione guidata la chiede): tutte tranne quelle a ogni uso.
  bool get stored => change != ChoiceChange.perUse;
}

/// Scelte dai dati (classi e sottoclassi, già controllate).
List<ClassChoice> classChoicesFrom(Object? choices) => [
      for (final ch in ((choices as List?) ?? const []).cast<Map>())
        ClassChoice(
          '${ch['feature']}',
          (ch['level']! as num).toInt(),
          (ch['count'] as num? ?? 0).toInt(),
          [
            for (final o in (ch['options']! as List).cast<Map>())
              ClassOption('${o['code']}', _names(o['name']),
                  prerequisite: (o['prerequisite'] as Map?)?.cast<String, Object?>(), repeatable: o['repeatable'] == true),
          ],
          featCategory: ch['featCategory'] as String?,
          countColumn: ch['countColumn'] as String?,
          countByLevel: {
            for (final MapEntry(:key, :value) in ((ch['countByLevel'] as Map?) ?? const {}).entries) int.parse('$key'): (value as num).toInt(),
          },
          change: ChoiceChange.values.byName('${ch['change']}'),
          pool: ch['pool'] as String?,
          pick: ch['pick'] as String?,
          from: [for (final id in (ch['from'] as List?) ?? const []) '$id'],
          spellLevel: (ch['spellLevel'] as num?)?.toInt(),
        ),
    ];
