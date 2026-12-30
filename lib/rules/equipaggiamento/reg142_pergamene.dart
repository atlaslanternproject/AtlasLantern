// REG142 — Trascrivere pergamene magiche (cartella: equipaggiamento).
// Regola: tempo e costo secondo il livello dell'incantesimo (tabella sotto); 8 ore per giorno;
// serve competenza in Arcano o nelle scorte da calligrafo e l'incantesimo preparato ogni giorno.
// Fonte: SRD 5.2.1 p. 103 (inglese).
// Esempio: livello 3 → 5 giorni e 150 mo.
// Test: test/rules/equipaggiamento/reg142_pergamene_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg142Info = RuleInfo(code: 'REG142', folder: 'equipaggiamento', file: 'reg142_pergamene', srdPage: 103);

/// Giorni e costo (monete di rame) per livello: indice 0 = trucchetto … 9.
const List<(int days, int costCp)> spellScrollCosts = [
  (1, 1500), (1, 2500), (3, 10000), (5, 15000), (10, 100000),
  (25, 150000), (40, 1000000), (50, 1250000), (60, 1500000), (120, 5000000),
];

/// Tempo e costo per [spellLevel] (0 = trucchetto). Fuori da 0–9: null.
(int days, int costCp)? spellScrollCost(int spellLevel) =>
    spellLevel < 0 || spellLevel >= spellScrollCosts.length ? null : spellScrollCosts[spellLevel];

/// Chi può trascrivere: competenza in Arcano o nelle scorte da calligrafo e incantesimo preparato.
bool canScribeScroll({required bool arcana, required bool calligrapher, required bool spellPrepared}) =>
    (arcana || calligrapher) && spellPrepared;
