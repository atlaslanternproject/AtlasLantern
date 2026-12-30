// REG087 — Colpo senz'armi (danni, presa, spinta) (cartella: combattimento).
// Regola: attacco in mischia con il corpo contro un bersaglio entro 1,5 m. Danni: tiro per colpire con Forza + bonus di competenza, 1 + Forza danni contundenti. Presa e spinta: il bersaglio fa un tiro salvezza su Forza o Destrezza (sceglie lui) con CD 8 + Forza + bonus di competenza; possibili solo se il bersaglio è al massimo di una taglia più grande; la presa richiede una mano libera. Spinta: 1,5 m indietro oppure Prono.
// Fonte: SRD 5.2.1 p. 190 (inglese).
// Esempio: Forza +3, competenza +2 → attacco +5, danni 4, CD 13.
// Test: test/rules/combattimento/reg087_colpo_senz_armi_test.dart. Solo Dart puro.
import '../base/explain.dart';
import '../base/rule_info.dart';
import '../carico/reg031_carico.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg087Info =
    RuleInfo(code: 'REG087', folder: 'combattimento', file: 'reg087_colpo_senz_armi', srdPage: 190);

/// Parte fissa della CD contro presa e spinta.
const int unarmedDcBase = 8;

/// Bonus al tiro per colpire: Forza + bonus di competenza.
Explained<int> unarmedAttackBonus(int strMod, int proficiency) => Explained.sum([
      ExplainStep('mod.ability', strMod, detail: 'str'),
      ExplainStep('prof', proficiency),
    ]);

/// Danni contundenti: 1 + Forza (mai sotto 0).
int unarmedDamage(int strMod) => 1 + strMod < 0 ? 0 : 1 + strMod;

/// CD del tiro salvezza contro presa o spinta (e per sfuggire alla presa): 8 + Forza + competenza.
Explained<int> unarmedSaveDc(int strMod, int proficiency) => Explained.sum([
      const ExplainStep('base', unarmedDcBase),
      ExplainStep('mod.ability', strMod, detail: 'str'),
      ExplainStep('prof', proficiency),
    ]);

/// Presa e spinta: il bersaglio può essere al massimo di una taglia più grande.
bool canGrappleOrShove(CreatureSize attacker, CreatureSize target) => target.index <= attacker.index + 1;
