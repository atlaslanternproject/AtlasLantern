// MOTORE DI BASE — condizioni (D&D 2024), verificate sull'SRD 5.2 (08/12/2026,
// glossario "Conditions": le 15 voci una per una).
// Ogni condizione è un elenco di EFFETTI (codici) che sta nel pacchetto
// `conditions_srd.json` (campo data.effects): qui solo la lettura dei codici, così
// il motore e i dati restano separati. Nessun testo: le parole nel compendio.
// Il DM ha l'ultima parola: gli effetti "a giudizio" (es. vedere la fonte della
// paura) li indica chi usa l'app con i parametri [sourceVisible], [within5ft].
// Se un codice nuovo compare nei dati e qui non c'è: si ignora (nessun blocco) e un
// test lo segnala. Solo Dart puro.
import 'ability.dart';
import 'd20_test.dart';

/// Codici delle condizioni (uguali a data.code nel pacchetto).
enum Condition {
  blinded, charmed, deafened, exhaustion, frightened, grappled, incapacitated,
  invisible, paralyzed, petrified, poisoned, prone, restrained, stunned, unconscious,
}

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

/// Effetti attivi: unione degli effetti delle condizioni (con quelle incluse, es.
/// Privo di sensi → Incapacitato + Prono). [effectsOf] = dati del pacchetto.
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

/// Effetto delle condizioni su una prova d20 di chi le ha.
class D20ConditionEffect {
  const D20ConditionEffect({this.advantage = 0, this.disadvantage = 0, this.autoFail = false});
  final int advantage;
  final int disadvantage;
  final bool autoFail;
}

D20ConditionEffect d20Effect(
  Set<String> fx,
  D20TestKind kind, {
  Ability? ability,
  bool needsSight = false,
  bool needsHearing = false,
  bool sourceVisible = true,
  bool againstGrappler = false,
}) {
  var adv = 0, dis = 0;
  var fail = false;
  switch (kind) {
    case D20TestKind.attack:
      if (fx.contains('disadvantage.attack')) dis++;
      if (fx.contains('advantage.attack')) adv++;
      if (fx.contains('disadvantage.attack.source_visible') && sourceVisible) dis++;
      if (fx.contains('disadvantage.attack.not_grappler') && !againstGrappler) dis++;
    case D20TestKind.check:
      if (fx.contains('disadvantage.check')) dis++;
      if (fx.contains('disadvantage.check.source_visible') && sourceVisible) dis++;
      if ((needsSight && fx.contains('fail.check.sight')) || (needsHearing && fx.contains('fail.check.hearing'))) fail = true;
    case D20TestKind.save:
      if (ability == Ability.dex && fx.contains('disadvantage.save.dex')) dis++;
      if ((ability == Ability.str && fx.contains('fail.save.str')) ||
          (ability == Ability.dex && fx.contains('fail.save.dex'))) {
        fail = true;
      }
  }
  return D20ConditionEffect(advantage: adv, disadvantage: dis, autoFail: fail);
}

/// Effetto delle condizioni del BERSAGLIO su chi lo attacca.
({int advantage, int disadvantage, bool autoCritOnHit}) attackedEffect(Set<String> fx, {required bool within5ft}) {
  var adv = 0, dis = 0;
  if (fx.contains('advantage.attacked')) adv++;
  if (fx.contains('disadvantage.attacked')) dis++;
  if (within5ft && fx.contains('advantage.attacked.within5ft')) adv++;
  if (!within5ft && fx.contains('disadvantage.attacked.beyond5ft')) dis++;
  return (advantage: adv, disadvantage: dis, autoCritOnHit: within5ft && fx.contains('crit.within5ft'));
}

/// Velocità in piedi con condizioni e Indebolimento (mai sotto 0).
int speedWithConditions(int baseFeet, Set<String> fx, {int exhaustionLevel = 0}) {
  if (fx.contains('speed.zero')) return 0;
  final v = baseFeet - 5 * exhaustionLevel;
  return v < 0 ? 0 : v;
}

/// Indebolimento 2024: −2 × livello ai d20; al livello 6 si muore.
int exhaustionD20Penalty(int level) => -2 * level;
bool exhaustionIsDeath(int level) => level >= 6;
