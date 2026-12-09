// REG010 — Bonus del tiro salvezza (cartella: tiri).
// Regola: modificatore della caratteristica + competenza (se competente) + altri bonus (es.
//   oggetti).
// Fonte: SRD 5.2.1 p. 188 (inglese).
// Esempio: Destrezza 14 (AST002), competente, livello 5 → +2 + 3 = +5.
// Test: test/rules/tiri/reg010_bonus_tiro_salvezza_test.dart. Solo Dart puro.
import '../base/explain.dart';
import '../base/rule_info.dart';
import '../caratteristiche/ast.dart';
import '../caratteristiche/reg002_modificatore.dart';
import '../caratteristiche/reg003_bonus_competenza.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg010Info = RuleInfo(code: 'REG010', folder: 'tiri', file: 'reg010_bonus_tiro_salvezza', srdPage: 188);

/// Tiro salvezza dai numeri già calcolati: "+2 (car) + 3 (comp) + 2 (oggetti) = +7".
Explained<int> savingThrowBonus({
  required int abilityMod,
  required bool proficient,
  required int proficiency,
  int bonus = 0,
}) => Explained.sum([
  ExplainStep('mod.ability', abilityMod),
  if (proficient) ExplainStep('prof', proficiency),
  if (bonus != 0) ExplainStep('bonus', bonus),
]);

/// Tiro salvezza dalla caratteristica CODIFICATA: il passaggio del modificatore porta il
/// codice (es. 'AST002'). [scores] deve contenere [ast].
Explained<int> savingThrowFor(
  Ast ast, {
  required Map<Ast, int> scores,
  required Set<Ast> proficient,
  required int level,
  int bonus = 0,
}) {
  final score = scores[ast];
  if (score == null) throw ArgumentError('manca il punteggio di ${ast.code}');
  return Explained.sum([
    ExplainStep('mod.ability', abilityModifier(score), detail: ast.code),
    if (proficient.contains(ast)) ExplainStep('prof', proficiencyBonus(level)),
    if (bonus != 0) ExplainStep('bonus', bonus),
  ]);
}
