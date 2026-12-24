// CLASSI — dati di una classe letti dal compendio (24/12/2026). Dati nel JSON
// (tool/compendium/source/classes/), comportamento nelle regole REG065–067.
// Schema di `data` (solo codici e numeri; i nomi dei privilegi e delle colonne sono quelli
// delle tabelle SRD 5.2.1 in italiano e in inglese):
//   hitDie        12                       Dado Vita (d12)
//   primary       {all: [AST…]} | {any: [AST…]}   caratteristiche primarie (tutte / una a scelta)
//   saves         [AST…, AST…]             competenze nei tiri salvezza
//   skills        {count: 2, from: [ABL…]} (from vuoto = qualsiasi abilità)
//   weapons       ["simple", "martial", "martialFinesseOrLight", "martialLight"]
//   armor         ["light", "medium", "heavy", "shields"]
//   tools         {ids: [TLS…]} | {count: 3, category: "instrument" | ["artisan", "instrument"]}
//   equipment     {a: {items: [{id, count, focus?} | {choose, count} | {name: {it, en}, count}], gp}, b…, c…}
//   subclassLevel 3 (REG024)
//   features      [{code, level, name: {it, en}}]  un elemento per privilegio e livello
//   columns       [{code, name: {it, en}, unit?: "feet", values: [20 valori]}]  (null = "—")
//   choices       [{feature, level, count | countColumn | countByLevel, featCategory?,
//                   options: [{code, name: {it, en}, prerequisite?: {level?, invocation?, cantrip?}, repeatable?}]}]
//                 featCategory = un talento di quella categoria (es. "fightingStyle"), opzioni vuote
//                 scelte dei privilegi (Ordine divino, Colpo brutale…), nomi delle opzioni dall'SRD
//   spellcasting  {ability: AST…, kind: "full" | "half" | "pact", cantrips?: [20], prepared: [20],
//                  slots?: [[slot per livello di incantesimo] × 20], pactSlots?: [20], slotLevel?: [20]}
// La lista degli incantesimi NON è copiata: viene da data.classes degli incantesimi.
// Ogni codice di un'altra voce (AST, ABL, TLS, WPN, ARM, OBJ) va anche in `links`.
// Test: test/rules/classi/class_data_test.dart. Solo Dart puro.
import 'class_check.dart';

export 'class_check.dart';

/// Tipi delle voci nel compendio.
const String classType = 'class';
const String subclassType = 'subclass';

/// Codice dei livelli della sottoclasse nella tabella ("Privilegio della sottoclasse").
const String subclassFeatureCode = 'subclassFeature';

/// Codice della lista degli incantesimi nei dati degli incantesimi (data.classes), dallo slug.
String classSpellListCode(String slug) => slug.replaceFirst('class.', '');

class ClassFeature {
  const ClassFeature(this.code, this.level, this.name);
  final String code;
  final int level;

  /// Nome nella tabella della classe, per lingua.
  final Map<String, String> name;
}

class ClassColumn {
  const ClassColumn(this.code, this.name, this.values, {this.unit});
  final String code;
  final Map<String, String> name;

  /// 20 valori, dal 1° al 20° livello (null = "—"): numeri o testi come "1d6", "+2".
  final List<Object?> values;

  /// "feet" = distanza in piedi (si mostra con le unità scelte).
  final String? unit;
}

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
      {this.featCategory, this.countColumn, this.countByLevel = const {}});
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
}

enum CasterKind { full, half, pact }

class ClassSpellcasting {
  const ClassSpellcasting({
    required this.ability,
    required this.kind,
    required this.prepared,
    this.cantrips,
    this.slots,
    this.pactSlots,
    this.slotLevel,
  });
  final String ability;
  final CasterKind kind;
  final List<int?> prepared;
  final List<int?>? cantrips;
  final List<List<int>>? slots;
  final List<int?>? pactSlots;
  final List<int?>? slotLevel;
}

class ClassData {
  const ClassData({
    required this.hitDie,
    required this.features,
    required this.columns,
    required this.subclassLevel,
    this.spellcasting,
    this.choices = const [],
  });
  final int hitDie;
  final List<ClassFeature> features;
  final List<ClassColumn> columns;
  final int subclassLevel;
  final ClassSpellcasting? spellcasting;
  final List<ClassChoice> choices;

  ClassColumn? column(String code) => columns.where((c) => c.code == code).firstOrNull;

  /// Lettura dei dati; null se non sono validi (vedi [classProblems]).
  static ClassData? fromData(Map<String, Object?> d) {
    if (classProblems(d).isNotEmpty) return null;
    List<int?> ints(Object? l) => [for (final v in l! as List) (v as num?)?.toInt()];
    final sc = d['spellcasting'] as Map?;
    return ClassData(
      hitDie: (d['hitDie']! as num).toInt(),
      subclassLevel: (d['subclassLevel']! as num).toInt(),
      features: classFeaturesFrom(d['features']),
      columns: [
        for (final c in ((d['columns'] as List?) ?? const []).cast<Map>())
          ClassColumn('${c['code']}', {for (final MapEntry(:key, :value) in (c['name']! as Map).entries) '$key': '$value'}, List.of(c['values']! as List), unit: c['unit'] as String?),
      ],
      choices: classChoicesFrom(d['choices']),
      spellcasting: sc == null
          ? null
          : ClassSpellcasting(
              ability: '${sc['ability']}',
              kind: CasterKind.values.byName('${sc['kind']}'),
              prepared: ints(sc['prepared']),
              cantrips: sc['cantrips'] == null ? null : ints(sc['cantrips']),
              slots: sc['slots'] == null ? null : [for (final r in sc['slots'] as List) [for (final v in r as List) (v as num).toInt()]],
              pactSlots: sc['pactSlots'] == null ? null : ints(sc['pactSlots']),
              slotLevel: sc['slotLevel'] == null ? null : ints(sc['slotLevel']),
            ),
    );
  }
}

Map<String, String> _names(Object? n) => {for (final MapEntry(:key, :value) in (n! as Map).entries) '$key': '$value'};

/// Privilegi dai dati (classi e sottoclassi, già controllati).
List<ClassFeature> classFeaturesFrom(Object? features) => [
      for (final f in (features! as List).cast<Map>()) ClassFeature('${f['code']}', (f['level']! as num).toInt(), _names(f['name'])),
    ];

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
        ),
    ];
