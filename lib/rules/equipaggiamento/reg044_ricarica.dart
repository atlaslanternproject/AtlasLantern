// REG044 — Ricarica (cartella: equipaggiamento).
// Regola: da un'arma con la proprietà ricarica si scaglia una sola munizione quando si usa
//   un'azione, un'azione bonus o una reazione per fare fuoco, qualunque sia il numero di
//   attacchi che si potrebbero fare.
// Fonte: SRD 5.2.1 p. 90 (inglese), "Loading".
// Esempio: due attacchi con l'azione di Attacco e una Balestra leggera → un solo tiro.
// Test: test/rules/equipaggiamento/reg044_ricarica_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg044Info = RuleInfo(code: 'REG044', folder: 'equipaggiamento', file: 'reg044_ricarica', srdPage: 90);

/// Tiri possibili con un'azione (o azione bonus, o reazione).
int shotsPerAction({required int attacks, required bool loading}) =>
    attacks <= 0 ? 0 : (loading ? 1 : attacks);
