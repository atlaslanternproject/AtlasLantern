// REG053 — Aumento dei punteggi di caratteristica da talento o background (cartella: origini).
// Regola: l'aumento si fa solo sulle caratteristiche indicate e in uno dei modi previsti
//   (es. +2 a una o +1 a due); un punteggio non supera il massimo (20, o 30 per i doni
//   epici): il punto in più si perde. Lo usa anche il background (REG054).
// Fonte: SRD 5.2.1 p. 87–88 (inglese): Ability Score Improvement, Grappler, Epic Boon.
// Esempio: Aumento dei punteggi con FOR 19 e +2 a Forza → 20 (1 punto perso, "capped").
// Dati: data.abilityIncrease delle voci TLN {abilities, options, max}.
// Test: test/rules/origini/reg053_aumento_caratteristica_test.dart. Solo Dart puro.
import '../base/rule_info.dart';
import '../caratteristiche/ast.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg053Info = RuleInfo(code: 'REG053', folder: 'origini', file: 'reg053_aumento_caratteristica', srdPage: 87);

/// Come si può aumentare: [abilities] ammesse, [options] (es. [[2], [1, 1]]), [max].
class AbilityIncrease {
  const AbilityIncrease({required this.abilities, required this.options, required this.max});

  final Set<Ast> abilities;
  final List<List<int>> options;
  final int max;

  static AbilityIncrease? fromData(Object? raw) {
    if (raw is! Map) return null;
    return AbilityIncrease(
      abilities: {for (final c in raw['abilities'] as List) ?Ast.byCode('$c')},
      options: [for (final o in raw['options'] as List) [for (final n in o as List) (n as num).toInt()]],
      max: (raw['max'] as num).toInt(),
    );
  }
}

/// Risultato: punteggi nuovi e caratteristiche fermate al massimo (punti persi).
class IncreaseResult {
  const IncreaseResult(this.scores, this.capped);

  final Map<Ast, int> scores;
  final Set<Ast> capped;
}

/// La scelta [choice] (caratteristica → aumento) è uno dei modi ammessi?
bool isValidIncrease(AbilityIncrease inc, Map<Ast, int> choice) {
  if (choice.isEmpty || !inc.abilities.containsAll(choice.keys)) return false;
  final picked = choice.values.toList()..sort();
  return inc.options.any((o) {
    final sorted = [...o]..sort();
    return sorted.length == picked.length && [for (var i = 0; i < sorted.length; i++) sorted[i] == picked[i]].every((x) => x);
  });
}

/// Applica l'aumento; null se la scelta non è ammessa (l'app lo spiega, il DM decide).
IncreaseResult? applyIncrease(Map<Ast, int> scores, AbilityIncrease inc, Map<Ast, int> choice) {
  if (!isValidIncrease(inc, choice)) return null;
  final out = Map.of(scores);
  final capped = <Ast>{};
  for (final MapEntry(key: a, value: n) in choice.entries) {
    final raw = (scores[a] ?? 0) + n;
    if (raw > inc.max) capped.add(a);
    out[a] = raw > inc.max ? ((scores[a] ?? 0) > inc.max ? scores[a]! : inc.max) : raw;
  }
  return IncreaseResult(out, capped);
}
