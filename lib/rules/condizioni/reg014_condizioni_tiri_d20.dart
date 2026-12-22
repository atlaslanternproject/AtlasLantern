// REG014 — Condizioni sui tiri d20 (cartella: condizioni).
// Regola: gli effetti attivi danno vantaggio, svantaggio o fallimento automatico ai tiri di chi le
//   ha, e vantaggio o svantaggio a chi lo attacca. Gli effetti "a giudizio" (fonte della paura
//   visibile, entro 1,5 m) li indica chi usa l'app.
// Fonte: SRD 5.2.1 p. 180 (inglese).
// Esempio: Avvelenato → svantaggio agli attacchi e alle prove; Paralizzato → fallisce i TS di Forza
//   e Destrezza.
// Test: test/rules/condizioni/reg014_condizioni_tiri_d20_test.dart. Solo Dart puro.
import '../base/rule_info.dart';
import '../caratteristiche/ast.dart';
import '../tiri/reg007_test_d20.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg014Info = RuleInfo(code: 'REG014', folder: 'condizioni', file: 'reg014_condizioni_tiri_d20', srdPage: 180);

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
  Ast? ability,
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
      if (ability == Ast.dex && fx.contains('disadvantage.save.dex')) dis++;
      if ((ability == Ast.str && fx.contains('fail.save.str')) ||
          (ability == Ast.dex && fx.contains('fail.save.dex'))) {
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
