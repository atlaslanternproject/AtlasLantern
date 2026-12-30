// REG083 — Iniziativa e sorpresa (cartella: combattimento).
// Regola: prova di Destrezza all'inizio del combattimento; chi è sorpreso tira con svantaggio. Se il DM usa i punteggi fissi: 10 + modificatore di Destrezza, +5 con vantaggio, −5 con svantaggio. Pareggi: decidono DM e giocatori.
// Fonte: SRD 5.2.1 p. 13 (inglese).
// Esempio: Destrezza +3 → punteggio 13; sorpreso → 8.
// Test: test/rules/combattimento/reg083_iniziativa_test.dart. Solo Dart puro.
import '../base/explain.dart';
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg083Info = RuleInfo(code: 'REG083', folder: 'combattimento', file: 'reg083_iniziativa', srdPage: 13);

/// Punteggio di Iniziativa fisso: 10 + Destrezza, +5 con vantaggio, −5 con svantaggio
/// ([advantage] +1 / 0 / −1; sorpresa = svantaggio).
Explained<int> initiativeScore(int dexMod, {int advantage = 0}) => Explained.sum([
      const ExplainStep('base', 10),
      ExplainStep('mod.ability', dexMod, detail: 'dex'),
      if (advantage != 0) ExplainStep(advantage > 0 ? 'advantage' : 'disadvantage', advantage > 0 ? 5 : -5),
    ]);

/// Vantaggio sul tiro di Iniziativa: la sorpresa (e l'Incapacitato) danno svantaggio, l'Invisibile
/// vantaggio; si annullano come sempre (REG004).
int initiativeAdvantage({bool surprised = false, bool incapacitated = false, bool invisible = false}) {
  final dis = surprised || incapacitated;
  if (dis == invisible) return 0;
  return invisible ? 1 : -1;
}
