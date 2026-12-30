// REG090 — Attacchi a distanza in mischia (cartella: combattimento).
// Regola: un tiro per colpire a distanza (arma, incantesimo o altro) ha svantaggio se sei entro 1,5 m da un nemico che ti vede e non è Incapacitato. Gittata normale e lunga: REG042.
// Fonte: SRD 5.2.1 p. 15 (inglese).
// Esempio: goblin accanto a te che ti vede → svantaggio con l'arco.
// Test: test/rules/combattimento/reg090_distanza_in_mischia_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg090Info =
    RuleInfo(code: 'REG090', folder: 'combattimento', file: 'reg090_distanza_in_mischia', srdPage: 15);

/// Svantaggio sul tiro a distanza per un nemico vicino (entro 5 piedi) che ti vede e non è Incapacitato.
bool rangedInMeleeDisadvantage({required bool enemyWithin5ft, bool enemySeesYou = true, bool enemyIncapacitated = false}) =>
    enemyWithin5ft && enemySeesYou && !enemyIncapacitated;
