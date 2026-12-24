// CLASSI — dati di una SOTTOCLASSE letti dal compendio (24/12/2026). Dati nel JSON
// (tool/compendium/source/classes/scl0xx_*/), stesso pacchetto delle classi.
// Schema di `data`:
//   class         "CLS001"                      la classe a cui appartiene
//   features      [{code, level, name: {it, en}}]  privilegi della sottoclasse (livelli della classe)
//   spells?       {"3": [SPL…], "5": […]}       incantesimi sempre preparati da quel livello
//   spellOptions? [{code, name: {it, en}, spells: {"3": […]}}]  una lista a scelta (Circolo della Terra)
//   choices?      come le classi (class_data.dart), es. Preda del cacciatore
// I nomi degli incantesimi NON sono copiati: si collegano gli ID (anche in `links`).
// Test: test/rules/classi/subclass_data_test.dart. Solo Dart puro.
import 'class_data.dart';

final RegExp _classId = RegExp(r'^CLS\d{3}$');
final RegExp _spellId = RegExp(r'^(SPL|CAN)\d{3}$');

/// Incantesimi per livello dai dati, null se non validi.
Map<int, List<String>>? _spellsByLevel(Object? m) {
  if (m is! Map || m.isEmpty) return null;
  final out = <int, List<String>>{};
  for (final MapEntry(:key, :value) in m.entries) {
    final level = int.tryParse('$key');
    if (level == null || level < 1 || level > 20 || value is! List || value.isEmpty || value.any((v) => v is! String || !_spellId.hasMatch(v))) return null;
    out[level] = value.cast<String>();
  }
  return out;
}

/// Problemi dei dati (vuoto = validi).
List<String> subclassProblems(Map<String, Object?> d) {
  final p = <String>[];
  if (d['class'] is! String || !_classId.hasMatch(d['class'] as String)) p.add('class: serve il codice della classe (CLS…)');
  final first = <String, int>{};
  p.addAll(classFeatureProblems(d['features'], first));
  if (d['spells'] != null && _spellsByLevel(d['spells']) == null) p.add('spells non valido');
  final opts = d['spellOptions'];
  if (opts != null && (opts is! List || opts.isEmpty || opts.any((o) => o is! Map || o['code'] is! String || _spellsByLevel(o['spells']) == null))) {
    p.add('spellOptions non valido');
  }
  p.addAll(classChoiceProblems(d['choices'], first));
  return p;
}

/// Una lista di incantesimi a scelta (es. Terra arida del Circolo della Terra).
class SubclassSpellOption {
  const SubclassSpellOption(this.code, this.name, this.spells);
  final String code;
  final Map<String, String> name;
  final Map<int, List<String>> spells;
}

class SubclassData {
  const SubclassData({required this.classId, required this.features, this.spells = const {}, this.spellOptions = const [], this.choices = const []});
  final String classId;
  final List<ClassFeature> features;

  /// Incantesimi sempre preparati, per livello della classe.
  final Map<int, List<String>> spells;
  final List<SubclassSpellOption> spellOptions;
  final List<ClassChoice> choices;

  /// Lettura dei dati; null se non sono validi (vedi [subclassProblems]).
  static SubclassData? fromData(Map<String, Object?> d) {
    if (subclassProblems(d).isNotEmpty) return null;
    return SubclassData(
      classId: d['class']! as String,
      features: classFeaturesFrom(d['features']),
      spells: _spellsByLevel(d['spells']) ?? const {},
      spellOptions: [
        for (final o in ((d['spellOptions'] as List?) ?? const []).cast<Map>())
          SubclassSpellOption('${o['code']}', {for (final MapEntry(:key, :value) in (o['name'] as Map? ?? const {}).entries) '$key': '$value'}, _spellsByLevel(o['spells'])!),
      ],
      choices: classChoicesFrom(d['choices']),
    );
  }
}
