// REG069 — Libro degli incantesimi (cartella: classi).
// Regola: il libro del Mago parte con sei incantesimi da Mago di 1° livello a scelta; a ogni
//   livello da Mago dopo il 1° se ne aggiungono due (di un livello per cui ha slot). Gli
//   incantesimi preparati si scelgono dal libro (quanti: REG067).
// Fonte: SRD 5.2.1 p. 78 (inglese), Wizard → Spellcasting → Spellbook.
// Esempio: Mago di 1° livello → 6 incantesimi nel libro, 4 preparati fra quei 6;
//   Mago di 3° livello → 10 nel libro; Chierico → nessun libro (0).
// Dati: data.spellcasting.spellbook {start, perLevel} della classe (30/12/2026): che una classe
//   abbia il libro lo dicono i dati, non il suo nome, così vale anche per le classi private.
// Test: test/rules/classi/reg069_libro_incantesimi_test.dart. Solo Dart puro.
import '../base/rule_info.dart';
import 'class_data.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg069Info = RuleInfo(code: 'REG069', folder: 'classi', file: 'reg069_libro_incantesimi', srdPage: 78);

/// Incantesimi nel libro della classe al [level] (0 = niente libro).
int spellbookSpells(ClassData c, int level) {
  final b = c.spellcasting?.spellbook;
  return b == null || level < 1 ? 0 : b.start + b.perLevel * (level - 1);
}
