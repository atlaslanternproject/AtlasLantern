// REG140 — Identificare un incantesimo in corso (cartella: incantesimi). Regola trovata fuori dall'elenco.
// Regola: un incantesimo non istantaneo ancora attivo si può identificare dai suoi effetti visibili
// con l'azione Studio e una prova di Intelligenza (Arcano) CD 15.
// Fonte: SRD 5.2.1 p. 106 (inglese).
// Esempio: prova 16 su un muro di fuoco → lo riconosci.
// Test: test/rules/incantesimi/reg140_identificare_incantesimo_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg140Info = RuleInfo(code: 'REG140', folder: 'incantesimi', file: 'reg140_identificare_incantesimo', srdPage: 106);

/// CD della prova di Intelligenza (Arcano).
const int identifySpellDc = 15;

/// Si può tentare: incantesimo non istantaneo, ancora attivo.
bool canTryIdentify({required bool instantaneous, required bool ongoing}) => !instantaneous && ongoing;

/// Riuscito con il totale della prova.
bool identifiesSpell(int checkTotal) => checkTotal >= identifySpellDc;
