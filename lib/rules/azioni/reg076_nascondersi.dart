// REG076 — Nascondersi [azione] (cartella: azioni).
// Regola: prova di Destrezza (Furtività) con CD 15, mentre sei Pesantemente oscurato o dietro
//   copertura di tre quarti o totale, e fuori dalla linea di vista dei nemici. Se riesci hai la
//   condizione Invisibile finché resti nascosto; il totale della prova diventa la CD per
//   trovarti con una prova di Saggezza (Percezione). Smetti di essere nascosto se fai un rumore
//   più forte di un sussurro, un nemico ti trova, fai un tiro per colpire o lanci un
//   incantesimo con componente verbale. Le condizioni le decide il DM: qui solo i numeri.
// Fonte: SRD 5.2.1 p. 183 (inglese), "Hide [Action]".
// Esempio: Furtività 17 → nascosto, CD 17 per trovarti; 14 → non nascosto.
// Test: test/rules/azioni/reg076_nascondersi_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg076Info = RuleInfo(code: 'REG076', folder: 'azioni', file: 'reg076_nascondersi', srdPage: 183);

/// CD della prova di Furtività per nascondersi.
const int hideDc = 15;

/// Esito: nascosto o no e, se nascosto, la CD per trovarti (= il totale della prova).
({bool hidden, int? findDc}) hideResult(int stealthTotal) =>
    stealthTotal >= hideDc ? (hidden: true, findDc: stealthTotal) : (hidden: false, findDc: null);

/// Una creatura ti trova se la sua prova di Saggezza (Percezione) raggiunge la CD.
bool findsHidden(int perceptionTotal, int findDc) => perceptionTotal >= findDc;
