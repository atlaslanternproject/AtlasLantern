// REG137 — Interagire con gli oggetti (cartella: combattimento). Regola trovata fuori dall'elenco.
// Regola: quando il tempo è poco (in combattimento) hai una sola interazione gratuita con un oggetto
// per turno, durante il movimento o un'azione; le altre richiedono l'azione Utilizzo.
// Fonte: SRD 5.2.1 p. 11 (inglese).
// Esempio: estrai la spada (gratis) e apri una porta (azione Utilizzo).
// Test: test/rules/combattimento/reg137_interagire_oggetti_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg137Info = RuleInfo(code: 'REG137', folder: 'combattimento', file: 'reg137_interagire_oggetti', srdPage: 11);

/// Interazioni gratuite con oggetti per turno.
const int freeObjectInteractionsPerTurn = 1;

/// Questa interazione (dopo [alreadyDone] in questo turno) richiede l'azione Utilizzo?
bool interactionNeedsUtilize(int alreadyDone) => alreadyDone >= freeObjectInteractionsPerTurn;
