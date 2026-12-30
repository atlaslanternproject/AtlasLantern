// INCANTESIMI — controllo dei dati di comportamento (spell_action.dart), 24/12/2026.
// Lo usano il controllo dei pacchetti (pack_validator.dart) e SpellAction.fromData:
// ogni problema dice quale campo non va. Campi nuovi: aggiungerli qui e nello schema.
// Test: test/rules/incantesimi/spell_action_test.dart. Solo Dart puro.
import '../caratteristiche/ast.dart';
import '../danni/dmg.dart';
import 'spell_action.dart';

/// Problemi dei dati (vuoto = validi). Lo usa il controllo dei pacchetti.
List<String> spellActionProblems(Map<String, Object?> d) {
  final p = <String>[];
  if (d['spell'] is! String || !RegExp(r'^(SPL|CAN)\d{3}$').hasMatch(d['spell']! as String)) p.add('spell non valido');
  if (d['batch'] is! int || (d['batch']! as int) < 1) p.add('batch non valido');
  if (d['attack'] != null && !SpellAttack.values.any((a) => a.name == d['attack'])) p.add('attack sconosciuto');
  if (d['save'] != null && Ast.byCode(d['save'] as String?) == null) p.add('save sconosciuto');
  if (d['onSave'] != null && !['half', 'none'].contains(d['onSave'])) p.add('onSave sconosciuto');
  if ((d['onSave'] != null) != (d['save'] != null)) p.add('onSave e save vanno insieme');
  if (d['count'] != null && (d['count'] is! int || (d['count']! as int) < 1)) p.add('count non valido');
  if (d['cantrip'] != null && !['dice', 'count'].contains(d['cantrip'])) p.add('cantrip sconosciuto');
  if (d['trigger'] != null && !spellTriggers.contains(d['trigger'])) p.add('trigger sconosciuto');
  final rolls = d['rolls'];
  // 29/12/2026: senza dadi va bene solo se c'è il tiro per colpire o il tiro salvezza.
  if (rolls is! List || (rolls.isEmpty && d['attack'] == null && d['save'] == null)) return p..add('rolls mancante');
  for (final r in rolls) {
    if (r is! Map) {
      p.add('roll non valido');
      continue;
    }
    if (SpellDice.parse(r['dice']) == null) p.add('dadi "${r['dice']}" non validi');
    final kind = SpellRollKind.values.where((k) => k.name == r['kind']).firstOrNull;
    if (kind == null) p.add('kind sconosciuto');
    final options = r['damageOptions'];
    if (options != null && (options is! List || options.length < 2 || options.any((c) => Dmg.byCode('$c') == null))) {
      p.add('damageOptions non valido');
    }
    if (options != null && r['damage'] != null) p.add('damage o damageOptions, non tutti e due');
    if (kind == SpellRollKind.damage && options == null && Dmg.byCode(r['damage'] as String?) == null) p.add('tipo di danno mancante');
    if (kind != SpellRollKind.damage && (r['damage'] != null || options != null)) p.add('tipo di danno solo per i danni');
    if (r['onHit'] == true && kind != SpellRollKind.damage) p.add('onHit solo per i danni');
    // 30/12/2026: campi facoltativi del singolo tiro.
    for (final k in ['noCrit', 'noSave', 'apart']) {
      if (r[k] != null && r[k] != true) p.add('$k vale solo true');
    }
    if (r['noSave'] == true && d['save'] == null) p.add('noSave senza tiro salvezza');
    if (r['label'] != null && !spellRollLabels.contains(r['label'])) p.add('label sconosciuta');
    if (r['note'] != null && !spellRollNotes.contains(r['note'])) p.add('note sconosciuta');
    if (r['onHit'] == true && d['attack'] != null) p.add('onHit non serve: l\'incantesimo ha già il tiro per colpire');
  }
  final up = d['upcast'];
  if (up != null) {
    if (up is! Map || up['from'] is! int || (up['from']! as int) < 1 || (up['from']! as int) > 9) return p..add('upcast.from non valido');
    if (up['every'] != null && (up['every'] is! int || (up['every']! as int) < 1)) p.add('upcast.every non valido');
    for (final a in (up['add'] as List?) ?? const []) {
      final ok =
          a is Map && a['roll'] is int && (a['roll']! as int) >= 0 && (a['roll']! as int) < rolls.length && (SpellDice.parse(a['dice']) != null || (a['flat'] is int && (a['flat']! as int) > 0));
      if (!ok) p.add('upcast.add non valido');
    }
    if (((up['add'] as List?) ?? const []).isEmpty && (up['count'] ?? 0) == 0) p.add('upcast senza aumento');
  }
  if (d['cantrip'] != null && up != null) p.add('un trucchetto non usa slot superiori');
  return p;
}
