// REG013 — Effetti delle condizioni attive (cartella: condizioni).
// Regola: ogni condizione è un elenco di effetti (codici nel compendio); gli effetti attivi sono
//   l'unione, comprese le condizioni incluse (es. Privo di sensi → Incapacitato + Prono). Codici
//   sconosciuti: si ignorano senza bloccare.
// Fonte: SRD 5.2.1 p. 180 (inglese).
// Esempio: Privo di sensi → effetti di Privo di sensi + Incapacitato + Prono.
// Test: test/rules/condizioni/reg013_effetti_condizioni_test.dart. Solo Dart puro.
import '../base/rule_info.dart';
import 'cnd.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg013Info = RuleInfo(code: 'REG013', folder: 'condizioni', file: 'reg013_effetti_condizioni', srdPage: 180);

/// Tutti i codici di effetto che il motore sa leggere (il test confronta i dati).
const Set<String> knownEffects = {
  'sense.cannot_see', 'fail.check.sight', 'advantage.attacked', 'disadvantage.attack',
  'no.attack.charmer', 'charmer.advantage.social', 'speed.zero',
  'disadvantage.attack.not_grappler', 'movable.by_grappler', 'sense.cannot_hear',
  'fail.check.hearing', 'disadvantage.check', 'no.actions', 'no.bonus_actions',
  'no.reactions', 'ends.concentration', 'no.speech', 'disadvantage.initiative',
  'levels.1_6', 'd20.minus2_per_level', 'speed.minus5ft_per_level', 'death.at_level6',
  'long_rest.minus1', 'advantage.initiative', 'concealed', 'disadvantage.attacked',
  'advantage.attack', 'includes.incapacitated', 'includes.prone', 'fail.save.str',
  'fail.save.dex', 'crit.within5ft', 'resistance.all', 'immune.poisoned', 'weight.x10',
  'no.aging', 'drops.held', 'unaware', 'crawl.only', 'stand.half_speed',
  'advantage.attacked.within5ft', 'disadvantage.attacked.beyond5ft',
  'disadvantage.check.source_visible', 'disadvantage.attack.source_visible',
  'no.move.closer_source', 'disadvantage.save.dex',
};

/// Effetti attivi: unione degli effetti delle condizioni (con quelle incluse).
/// [effectsOf] = dati del pacchetto conditions_srd.json (campo data.effects).
Set<String> activeEffects(Set<Condition> active, Map<Condition, List<String>> effectsOf) {
  final all = <String>{};
  final todo = [...active];
  final seen = <Condition>{};
  while (todo.isNotEmpty) {
    final c = todo.removeLast();
    if (!seen.add(c)) continue;
    for (final e in effectsOf[c] ?? const <String>[]) {
      all.add(e);
      if (e.startsWith('includes.')) {
        final inc = Condition.values.where((x) => x.name == e.substring(9)).firstOrNull;
        if (inc != null) todo.add(inc);
      }
    }
  }
  return all;
}
