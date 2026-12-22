// REG035 — Sintonia (massimo 3 oggetti) (cartella: oggetti).
// Regola: al massimo 3 oggetti magici in sintonia. Oltre il limite parte un avviso al DM, che
//   decide: nessun blocco automatico.
// Fonte: SRD 5.2.1 p. 103 (inglese).
// Esempio: 4 oggetti in sintonia → avviso (4 su 3).
// Test: test/rules/oggetti/reg035_sintonia_test.dart. Solo Dart puro.
import '../base/rule_info.dart';
import '../scheda/reg025_controlli_scheda.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg035Info = RuleInfo(code: 'REG035', folder: 'oggetti', file: 'reg035_sintonia', srdPage: 103);

/// Oggetti in sintonia ammessi.
const int maxAttunedItems = 3;

/// Avviso al DM se si superano i 3 oggetti in sintonia.
RuleNotice? checkAttunement(int attuned) => attuned > maxAttunedItems
    ? RuleNotice('attunement_over', NoticeKind.choice, sheet: attuned, rules: maxAttunedItems)
    : null;
