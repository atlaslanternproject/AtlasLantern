// REG120 — Lanciare con uno slot superiore (cartella: incantesimi).
// Regola: con uno slot più alto del livello dell'incantesimo, l'incantesimo prende il livello dello
// slot per quel lancio; alcuni hanno effetti più forti ("Usare uno slot di livello superiore").
// Fonte: SRD 5.2.1 p. 104 (inglese).
// Esempio: Dardo incantato (1°) con uno slot di 3° → è di 3° livello, 2 livelli sopra.
// Test: test/rules/incantesimi/reg120_slot_superiore_test.dart. Solo Dart puro.
import '../base/rule_info.dart';
import 'reg118_slot_componenti.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg120Info = RuleInfo(code: 'REG120', folder: 'incantesimi', file: 'reg120_slot_superiore', srdPage: 104);

/// Livello effettivo del lancio (null se lo slot è troppo basso).
int? castLevel(int spellLevel, int slotLevel) => slotFits(spellLevel, slotLevel) ? slotLevel : null;

/// Livelli sopra il livello base (per i dadi in più); 0 se non si sale.
int levelsAboveBase(int spellLevel, int slotLevel) =>
    slotFits(spellLevel, slotLevel) ? slotLevel - spellLevel : 0;
