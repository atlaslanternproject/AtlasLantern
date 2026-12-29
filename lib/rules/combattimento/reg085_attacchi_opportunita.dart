// REG085 — Attacchi di opportunità (cartella: combattimento).
// Regola: quando una creatura che vedi esce dalla tua portata usando il suo movimento, la sua azione, azione bonus o reazione, puoi usare la tua reazione per un attacco in mischia (arma o colpo senz'armi) subito prima che esca. Non lo provoca chi ha usato Disimpegno, chi si teletrasporta o chi viene spostato senza usare movimento, azione, azione bonus o reazione. La posizione la decide il tavolo: qui arrivano solo i dati.
// Fonte: SRD 5.2.1 p. 15 (inglese).
// Esempio: esce dalla portata camminando → sì; spinto da un'esplosione → no.
// Test: test/rules/combattimento/reg085_attacchi_opportunita_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg085Info =
    RuleInfo(code: 'REG085', folder: 'combattimento', file: 'reg085_attacchi_opportunita', srdPage: 15);

/// Come la creatura esce dalla portata.
enum LeaveMode { ownMovement, action, teleport, forcedMovement }

/// Provoca un attacco di opportunità? [seen] = chi attacca la vede; [hasReaction] = ha ancora la
/// reazione; [disengaged] = ha usato Disimpegno in questo turno.
bool provokesOpportunityAttack({
  required bool leavesReach,
  required LeaveMode mode,
  bool seen = true,
  bool hasReaction = true,
  bool disengaged = false,
}) =>
    leavesReach &&
    seen &&
    hasReaction &&
    !disengaged &&
    (mode == LeaveMode.ownMovement || mode == LeaveMode.action);
