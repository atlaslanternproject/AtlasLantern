// REG114 — In fiamme (cartella: pericoli).
// Regola: una creatura o un oggetto in fiamme subisce 1d4 danni da fuoco all'inizio di ogni
// suo turno. Con un'azione ti spegni mettendoti Prono e rotolando; il fuoco si spegne anche se
// viene annaffiato, immerso o soffocato.
// Fonte: SRD 5.2.1 p. 178 (inglese).
// Esempio: 2 turni in fiamme → 2d4 danni da fuoco.
// Test: test/rules/pericoli/reg114_in_fiamme_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg114Info = RuleInfo(code: 'REG114', folder: 'pericoli', file: 'reg114_in_fiamme', srdPage: 178);

/// Dado dei danni all'inizio di ogni turno.
const String burningDamageDice = '1d4';

/// Modi per spegnersi.
enum Extinguish { stopDropRoll, doused, submerged, suffocated }

/// Spegnersi da soli (rotolare) costa un'azione e lascia Proni.
bool extinguishCostsAction(Extinguish how) => how == Extinguish.stopDropRoll;
bool extinguishLeavesProne(Extinguish how) => how == Extinguish.stopDropRoll;
