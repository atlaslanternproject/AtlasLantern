// REG012 — Prove passive (Percezione passiva in evidenza) (cartella: tiri).
// Regola: 10 + bonus della prova (compresi gli oggetti); +5 con vantaggio, −5 con svantaggio. L'SRD
//   2024 la definisce solo per la Percezione: per le altre abilità è la stessa formula (prova
//   passiva).
// Fonte: SRD 5.2.1 p. 187 (inglese).
// Esempio: Saggezza 15, competente in Percezione, livello 1 → 10 + 2 + 2 = 14.
// Test: test/rules/tiri/reg012_prove_passive_test.dart. Solo Dart puro.
import '../base/explain.dart';
import '../base/rule_info.dart';
import '../caratteristiche/abl.dart';
import '../caratteristiche/ast.dart';
import '../caratteristiche/reg002_modificatore.dart';
import '../caratteristiche/reg003_bonus_competenza.dart';
import 'reg004_vantaggio_svantaggio.dart';
import 'reg010_bonus_tiro_salvezza.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg012Info = RuleInfo(code: 'REG012', folder: 'tiri', file: 'reg012_prove_passive', srdPage: 187);

/// Percezione passiva (10 + bonus della prova) dai numeri già calcolati.
Explained<int> passivePerception({
  required int wisMod,
  required bool proficient,
  required int proficiency,
  int bonus = 0,
}) => Explained.sum([
  const ExplainStep('base', 10),
  ...savingThrowBonus(
    abilityMod: wisMod,
    proficient: proficient,
    proficiency: proficiency,
    bonus: bonus,
  ).steps,
]);

/// Valore passivo di un'abilità CODIFICATA (Abl): la caratteristica viene dall'abilità.
/// [mode]: vantaggio +5, svantaggio −5 (glossario "Passive Perception").
Explained<int> passiveCheck(
  Abl abl, {
  required Map<Ast, int> scores,
  required Set<Abl> proficient,
  required int level,
  int bonus = 0,
  RollMode mode = RollMode.normal,
}) {
  final score = scores[abl.ast];
  if (score == null) throw ArgumentError('manca il punteggio di ${abl.ast.code}');
  return Explained.sum([
    const ExplainStep('base', 10),
    ExplainStep('mod.ability', abilityModifier(score), detail: abl.ast.code),
    if (proficient.contains(abl)) ExplainStep('prof', proficiencyBonus(level)),
    if (bonus != 0) ExplainStep('bonus', bonus),
    if (mode != RollMode.normal) ExplainStep('passive.mode', mode == RollMode.advantage ? 5 : -5),
  ]);
}
