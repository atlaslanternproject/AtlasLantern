// REG138 — Attaccanti e bersagli non visti (cartella: combattimento). Regola trovata fuori dall'elenco.
// Regola: attaccare un bersaglio che non vedi → svantaggio (se non è dove hai mirato, manchi).
// Se il bersaglio non vede te → vantaggio. Se eri nascosto, l'attacco rivela dove sei.
// Fonte: SRD 5.2.1 p. 14 (inglese).
// Esempio: nessuno dei due si vede → vantaggio e svantaggio si annullano.
// Test: test/rules/combattimento/reg138_non_visti_test.dart. Solo Dart puro.
import '../base/rule_info.dart';
import '../tiri/reg004_vantaggio_svantaggio.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg138Info = RuleInfo(code: 'REG138', folder: 'combattimento', file: 'reg138_non_visti', srdPage: 14);

/// Tiro per colpire in base a chi vede chi (altre fonti si sommano con REG004).
RollMode unseenRollMode({required bool youSeeTarget, required bool targetSeesYou}) => resolveRollMode(
      advantageSources: targetSeesYou ? 0 : 1,
      disadvantageSources: youSeeTarget ? 0 : 1,
    );
