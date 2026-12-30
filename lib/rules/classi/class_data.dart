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
//   choices       scelte dei privilegi (Ordine divino, Colpo brutale, Maestria…): schema in class_choice.dart
//   spellcasting  {ability: AST…, kind: "full" | "half" | "pact", cantrips?: [20], prepared: [20],
//                  slots?: [[slot per livello di incantesimo] × 20], pactSlots?: [20], slotLevel?: [20],
//                  spellbook?: {start: 6, perLevel: 2},   libro degli incantesimi (REG069)
//                  swapOnLevel?: ["cantrips", "prepared"]}   salendo di livello se ne può sostituire uno
//                  ("Whenever you gain a … level, you can replace one…", SRD 5.2.1 pp. 32, 35, 42, 66, 71)
//   grants, recommended, standardArray   cosa dà la classe e i consigli dell'SRD: class_grants.dart
// La lista degli incantesimi NON è copiata: viene da data.classes degli incantesimi.
// Ogni codice di un'altra voce (AST, ABL, TLS, WPN, WPM, ARM, OBJ, DMG, CLS) va anche in `links`.
// Test: test/rules/classi/class_data_test.dart. Solo Dart puro.
import 'class_check.dart';
import 'class_choice.dart';
import 'class_grants.dart';

export 'class_check.dart';
export 'class_choice.dart';
export 'class_grants.dart';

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
    this.spellbook,
    this.swapOnLevel = const {},
  });
  final String ability;
  final CasterKind kind;
  final List<int?> prepared;
  final List<int?>? cantrips;
  final List<List<int>>? slots;
  final List<int?>? pactSlots;
  final List<int?>? slotLevel;

  /// Libro degli incantesimi: quanti all'inizio e quanti in più a ogni livello (null = niente libro).
  final ({int start, int perLevel})? spellbook;

  /// Cosa si può sostituire (uno) salendo di livello nella classe: 'cantrips', 'prepared'.
  final Set<String> swapOnLevel;
}

class ClassData {
  const ClassData({
    required this.hitDie,
    required this.features,
    required this.columns,
    required this.subclassLevel,
    this.spellcasting,
    this.choices = const [],
    this.weapons = const [],
    this.armor = const [],
    this.grants = const [],
    this.recommended = const {},
    this.standardArray = const {},
  });
  final int hitDie;
  final List<ClassFeature> features;
  final List<ClassColumn> columns;
  final int subclassLevel;
  final ClassSpellcasting? spellcasting;
  final List<ClassChoice> choices;

  /// Categorie di armi e armature in cui la classe è addestrata.
  final List<String> weapons;
  final List<String> armor;

  /// Cosa danno i privilegi (lingue, incantesimi sempre preparati, difesa senza armatura).
  final List<ClassGrant> grants;

  /// Consigliati dal testo SRD: 'cantrips', 'prepared', 'book' → codici.
  final Map<String, List<String>> recommended;

  /// Serie standard consigliata (AST… → valore), vuota se la classe non la dice (REG145).
  final Map<String, int> standardArray;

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
      weapons: [for (final w in d['weapons']! as List) '$w'],
      armor: [for (final a in d['armor']! as List) '$a'],
      grants: [for (final g in ((d['grants'] as List?) ?? const []).cast<Map>()) ClassGrant.fromData(g)],
      recommended: {
        for (final MapEntry(:key, :value) in ((d['recommended'] as Map?) ?? const {}).entries) '$key': [for (final x in value as List) '$x'],
      },
      standardArray: {
        for (final MapEntry(:key, :value) in ((d['standardArray'] as Map?) ?? const {}).entries) '$key': (value as num).toInt(),
      },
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
              spellbook: switch (sc['spellbook']) {
                final Map b => (start: (b['start'] as num).toInt(), perLevel: (b['perLevel'] as num).toInt()),
                _ => null,
              },
              swapOnLevel: {for (final x in (sc['swapOnLevel'] as List?) ?? const []) '$x'},
            ),
    );
  }
}

Map<String, String> _names(Object? n) => {for (final MapEntry(:key, :value) in (n! as Map).entries) '$key': '$value'};

/// Privilegi dai dati (classi e sottoclassi, già controllati).
List<ClassFeature> classFeaturesFrom(Object? features) => [
      for (final f in (features! as List).cast<Map>()) ClassFeature('${f['code']}', (f['level']! as num).toInt(), _names(f['name'])),
    ];
