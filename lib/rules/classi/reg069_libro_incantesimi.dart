// REG069 — Libro degli incantesimi (cartella: classi).
// Regola: il libro del Mago parte con sei incantesimi da Mago di 1° livello a scelta; a ogni
//   livello da Mago dopo il 1° se ne aggiungono due (di un livello per cui ha slot). Gli
//   incantesimi preparati si scelgono dal libro (quanti: REG067).
// Fonte: SRD 5.2.1 p. 78 (inglese), Wizard → Spellcasting → Spellbook.
// Esempio: Mago di 1° livello → 6 incantesimi nel libro, 4 preparati fra quei 6;
//   Mago di 3° livello → 10 nel libro; Chierico → nessun libro (0).
// Dati: la lista degli incantesimi della classe (slug "class.wizard" → "wizard").
// Test: test/rules/classi/reg069_libro_incantesimi_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg069Info = RuleInfo(code: 'REG069', folder: 'classi', file: 'reg069_libro_incantesimi', srdPage: 78);

/// Lista della classe che ha il libro degli incantesimi.
const String spellbookList = 'wizard';

/// Incantesimi nel libro al primo livello e in più a ogni livello dopo.
const int spellbookStart = 6;
const int spellbookPerLevel = 2;

/// Incantesimi nel libro per la classe con lista [spellList] al [level] (0 = niente libro).
int spellbookSpells(String spellList, int level) =>
    spellList != spellbookList || level < 1 ? 0 : spellbookStart + spellbookPerLevel * (level - 1);
