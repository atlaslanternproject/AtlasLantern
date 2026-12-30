// CLASSI — controllo dei dati di una classe (class_data.dart), 24/12/2026.
// Lo usano il controllo dei pacchetti (pack_validator.dart) e ClassData.fromData: ogni
// problema dice quale campo non va. Controlla che ogni tabella abbia i 20 livelli.
// Campi nuovi: aggiungerli qui e nello schema. Test: test/rules/classi/class_data_test.dart.
// Solo Dart puro.
import 'class_choice.dart';
import 'class_grants.dart';

final RegExp _code = RegExp(r'^[a-z][A-Za-z]+$');
final RegExp _ast = RegExp(r'^AST00[1-6]$');
final RegExp _abl = RegExp(r'^ABL\d{3}$');
final RegExp _fromId = RegExp(r'^(ABL|DMG|WPM|CLS)\d{3}$');

const Set<String> _weapons = {'simple', 'martial', 'martialFinesseOrLight', 'martialLight'};
const Set<String> _armor = {'light', 'medium', 'heavy', 'shields'};

bool _names(Object? n) => n is Map && n['it'] is String && n['en'] is String && (n['it'] as String).isNotEmpty && (n['en'] as String).isNotEmpty;

bool _twenty(Object? l, {bool nullable = true}) =>
    l is List && l.length == 20 && l.every((v) => (nullable && v == null) || v is num || v is String);

List<String> _spellProblems(Object? sc) {
  if (sc == null) return const [];
  if (sc is! Map) return ['spellcasting non valido'];
  final p = <String>[];
  if (sc['ability'] is! String || !_ast.hasMatch(sc['ability'] as String)) p.add('spellcasting.ability non valido');
  final kind = sc['kind'];
  if (kind != 'full' && kind != 'half' && kind != 'pact') return p..add('spellcasting.kind non valido');
  if (!_twenty(sc['prepared'])) p.add('spellcasting.prepared: servono 20 livelli');
  final swap = sc['swapOnLevel'];
  if (swap != null && (swap is! List || swap.any((x) => x != 'cantrips' && x != 'prepared'))) p.add('spellcasting.swapOnLevel non valido');
  if (kind != 'half' && !_twenty(sc['cantrips'])) p.add('spellcasting.cantrips: servono 20 livelli');
  if (kind == 'pact') {
    if (!_twenty(sc['pactSlots'])) p.add('spellcasting.pactSlots: servono 20 livelli');
    if (!_twenty(sc['slotLevel'])) p.add('spellcasting.slotLevel: servono 20 livelli');
  } else {
    final slots = sc['slots'];
    final width = kind == 'full' ? 9 : 5;
    if (slots is! List || slots.length != 20 || slots.any((r) => r is! List || r.length != width || r.any((v) => v is! int || v < 0))) {
      p.add('spellcasting.slots: servono 20 livelli da $width numeri');
    }
  }
  return p;
}

/// Scelte dei privilegi (Ordine divino, Colpo brutale, Suppliche occulte…): ogni scelta sta
/// su un privilegio che esiste, al suo livello o dopo; opzioni con codice unico e nomi IT/EN.
/// Quante: count (numero fisso), countColumn (una colonna della tabella, es. Suppliche occulte)
/// o countByLevel ({"2": 2, "10": 4}: quante in tutto da quel livello). Ogni scelta dice quando
/// si cambia (change); le scelte a ogni uso possono condividere il limite di un'altra (pool);
/// pick/from/spellLevel per le scelte senza elenco (schema in class_choice.dart).
List<String> _choiceProblems(Object? choices, Map<String, int> featureLevels, Set<String> columns) {
  bool countOk(Map c) {
    final byLevel = c['countByLevel'];
    if (byLevel != null) {
      return byLevel is Map && byLevel.isNotEmpty && byLevel.entries.every((e) => (int.tryParse('${e.key}') ?? 0) >= 1 && (int.tryParse('${e.key}') ?? 0) <= 20 && e.value is int);
    }
    if (c['countColumn'] != null) return columns.contains(c['countColumn']);
    if (c['pool'] != null) return c['count'] == null;
    return c['count'] is int && (c['count'] as int) > 0;
  }

  if (choices == null) return const [];
  if (choices is! List) return ['choices non valido'];
  final p = <String>[];
  for (final c in choices) {
    final feature = c is Map ? c['feature'] : null;
    if (c is! Map || feature is! String || !featureLevels.containsKey(feature) || c['level'] is! int || !countOk(c) || c['options'] is! List ||
        ((c['options'] as List).isEmpty && c['featCategory'] is! String && c['pick'] is! String)) {
      p.add('scelta non valida: ${c is Map ? feature : c}');
      continue;
    }
    if ((c['level'] as int) < featureLevels[feature]! || (c['level'] as int) > 20) p.add('scelta $feature: livello prima del privilegio');
    p.addAll(_timingProblems(c, choices));
    final seen = <String>{};
    for (final o in c['options'] as List) {
      if (o is! Map || o['code'] is! String || !_code.hasMatch(o['code'] as String) || !_names(o['name']) || !seen.add(o['code'] as String)) {
        p.add('opzione non valida in $feature: ${o is Map ? o['code'] : o}');
      } else if (o['prerequisite'] != null && o['prerequisite'] is! Map) {
        p.add('prerequisito non valido in $feature: ${o['code']}');
      }
      if (o is Map) p.addAll(grantProblems(o['grants'], 'opzione ${o['code']}', _weapons, _armor));
    }
  }
  return p;
}

/// Problemi delle scelte (anche delle sottoclassi): [featureLevels] = primo livello di ogni privilegio.
List<String> classChoiceProblems(Object? choices, Map<String, int> featureLevels, [Set<String> columns = const {}]) =>
    _choiceProblems(choices, featureLevels, columns);

/// Problemi dei privilegi (codice, livello 1-20, nomi IT/EN); riempie [firstLevel] col primo livello di ciascuno.
List<String> classFeatureProblems(Object? features, Map<String, int> firstLevel) {
  if (features is! List || features.isEmpty) return ['features mancante'];
  final p = <String>[];
  for (final f in features) {
    if (f is! Map || f['code'] is! String || !_code.hasMatch(f['code'] as String) || f['level'] is! int || !_names(f['name'])) {
      p.add('privilegio non valido: $f');
      continue;
    }
    final l = f['level'] as int;
    if (l < 1 || l > 20) p.add('privilegio ${f['code']}: level fuori da 1-20');
    final code = f['code'] as String;
    if (!firstLevel.containsKey(code) || firstLevel[code]! > l) firstLevel[code] = l;
  }
  return p;
}

/// Problemi dei dati (vuoto = validi).
List<String> classProblems(Map<String, Object?> d) {
  final p = <String>[];
  if (!const {6, 8, 10, 12}.contains(d['hitDie'])) p.add('hitDie non valido (6, 8, 10 o 12)');
  final primary = d['primary'];
  final pList = primary is Map ? (primary['all'] ?? primary['any']) : null;
  if (pList is! List || pList.isEmpty || pList.any((a) => a is! String || !_ast.hasMatch(a))) p.add('primary non valido');
  final saves = d['saves'];
  if (saves is! List || saves.length != 2 || saves.any((a) => a is! String || !_ast.hasMatch(a))) p.add('saves: servono 2 caratteristiche');
  final skills = d['skills'];
  if (skills is! Map || skills['count'] is! int || skills['from'] is! List || (skills['from'] as List).any((s) => s is! String || !_abl.hasMatch(s))) {
    p.add('skills non valido');
  }
  if (d['weapons'] is! List || (d['weapons'] as List).any((w) => !_weapons.contains(w))) p.add('weapons non valido');
  if (d['armor'] is! List || (d['armor'] as List).any((a) => !_armor.contains(a))) p.add('armor non valido');
  if (d['equipment'] is! Map || !(d['equipment'] as Map).containsKey('a')) p.add('equipment non valido');
  if (d['subclassLevel'] != 3) p.add('subclassLevel: nel 2024 è sempre 3 (REG024)');
  final firstLevel = <String, int>{};
  final featureProblems = classFeatureProblems(d['features'], firstLevel);
  p.addAll(featureProblems);
  if (featureProblems.contains('features mancante')) return p;
  if (!firstLevel.containsValue(1)) p.add('nessun privilegio al 1° livello');
  for (final c in (d['columns'] as List?) ?? const []) {
    if (c is! Map || c['code'] is! String || !_names(c['name']) || !_twenty(c['values'])) p.add('colonna non valida: ${c is Map ? c['code'] : c}');
  }
  p.addAll(_spellProblems(d['spellcasting']));
  final columns = {for (final c in (d['columns'] as List?) ?? const []) if (c is Map) '${c['code']}'};
  p.addAll(_choiceProblems(d['choices'], firstLevel, columns));
  p.addAll(creationDataProblems(d, firstLevel, _weapons, _armor));
  return p;
}

/// Quando si cambia (obbligatorio), limite condiviso (pool) e scelte senza elenco (pick, from, spellLevel).
List<String> _timingProblems(Map c, List choices) {
  final feature = c['feature'];
  final p = <String>[];
  if (!ChoiceChange.values.any((v) => v.name == c['change'])) p.add('scelta $feature: change mancante o non valido (never, levelUp, longRest, shortRest, perUse)');
  final pool = c['pool'];
  if (pool != null &&
      (c['change'] != 'perUse' || !choices.any((o) => o is Map && o['feature'] == pool && o['change'] == 'perUse' && o['pool'] == null))) {
    p.add('scelta $feature: pool deve indicare una scelta a ogni uso');
  }
  final pick = c['pick'];
  if (pick != null && !choicePicks.contains(pick)) p.add('scelta $feature: pick non valido');
  final from = c['from'];
  if (from != null && (from is! List || from.isEmpty || from.any((id) => id is! String || !_fromId.hasMatch(id)))) {
    p.add('scelta $feature: from non valido');
  }
  if (c['attackKind'] != null && (pick != 'weaponMastery' || !const {'melee', 'ranged'}.contains(c['attackKind']))) {
    p.add('scelta $feature: attackKind non valido');
  }
  final sl = c['spellLevel'];
  if (sl != null && (sl is! int || sl < 1 || sl > 9 || pick != 'spell')) p.add('scelta $feature: spellLevel non valido');
  return p;
}
