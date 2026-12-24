// SPECIE — controllo dei dati di una specie (species_data.dart), 24/12/2026.
// Lo usano il controllo dei pacchetti (pack_validator.dart) e SpeciesData.fromData:
// ogni problema dice quale campo non va. Campi nuovi: aggiungerli qui e nello schema.
// Test: test/rules/specie/species_data_test.dart. Solo Dart puro.
import '../carico/reg031_carico.dart';
import '../oggetti/reg033_usi_cariche.dart';

final RegExp _code = RegExp(r'^[a-z][A-Za-z]+$');
final RegExp _entryId = RegExp(r'^[A-Z]{3}\d{3}$');

/// Codici di altre voci citati nei dati (SPL…, CND…, DMG…): devono stare anche in `links`.
Set<String> speciesLinkedIds(Object? node) => switch (node) {
      final String s when _entryId.hasMatch(s) => {s},
      final Map m => {for (final v in m.values) ...speciesLinkedIds(v)},
      final List l => {for (final v in l) ...speciesLinkedIds(v)},
      _ => const {},
    };

List<String> _usesProblems(Map d, String where) => [
      if (d['uses'] != null && d['uses'] != 'pb' && (d['uses'] is! int || (d['uses']! as int) < 1)) '$where: uses non valido',
      if (d['recharge'] != null && !Recharge.values.any((r) => r.name == d['recharge'])) '$where: recharge sconosciuto',
      if ((d['uses'] != null) != (d['recharge'] != null)) '$where: uses e recharge vanno insieme',
    ];

List<String> _spellsProblems(Object? raw, String where) {
  if (raw == null) return const [];
  if (raw is! Map) return ['$where: spells non valido'];
  return [
    for (final MapEntry(:key, :value) in raw.entries)
      if (int.tryParse('$key') == null || value is! List || value.any((s) => s is! String || !RegExp(r'^(CAN|SPL)\d{3}$').hasMatch(s)))
        '$where: spells "$key" non valido',
  ];
}

/// Problemi dei dati (vuoto = validi).
List<String> speciesProblems(Map<String, Object?> d) {
  final p = <String>[];
  if (d['creatureType'] != 'humanoid') p.add('creatureType non valido (nell\'SRD tutte le specie sono umanoidi)');
  final sizes = d['sizes'];
  if (sizes is! List || sizes.isEmpty || sizes.any((s) => !CreatureSize.values.any((c) => c.name == s))) p.add('sizes non valido');
  if (d['speed'] is! int || (d['speed']! as int) < 5) p.add('speed non valido');
  final traits = d['traits'];
  if (traits is! List || traits.isEmpty) return p..add('traits mancante');
  final codes = <String>{};
  for (final t in traits) {
    if (t is! Map || t['code'] is! String || !_code.hasMatch(t['code'] as String)) {
      p.add('tratto senza code valido');
      continue;
    }
    final w = 'tratto ${t['code']}';
    if (!codes.add(t['code'] as String)) p.add('$w ripetuto');
    if (t['level'] != null && (t['level'] is! int || (t['level']! as int) < 1 || (t['level']! as int) > 20)) p.add('$w: level non valido');
    p.addAll(_usesProblems(t, w));
    p.addAll(_spellsProblems(t['spells'], w));
  }
  final choice = d['choice'];
  if (choice != null) {
    if (choice is! Map || !codes.contains(choice['trait'])) return p..add('choice.trait non è un tratto della specie');
    final options = choice['options'];
    if (options is! List || options.length < 2) return p..add('choice: servono almeno due opzioni');
    final seen = <String>{};
    for (final o in options) {
      if (o is! Map || o['code'] is! String || !_code.hasMatch(o['code'] as String) || !seen.add(o['code'] as String)) {
        p.add('opzione senza code valido o ripetuta');
        continue;
      }
      p.addAll(_usesProblems(o, 'opzione ${o['code']}'));
      p.addAll(_spellsProblems(o['spells'], 'opzione ${o['code']}'));
    }
  }
  return p;
}
