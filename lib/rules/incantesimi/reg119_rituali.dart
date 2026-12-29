// REG119 — Rituali (cartella: incantesimi).
// Regola: un incantesimo con l'etichetta Rituale, se preparato, si può lanciare come rituale:
// richiede 10 minuti in più e non consuma slot (quindi non si lancia a un livello superiore).
// Fonte: SRD 5.2.1 p. 187 (glossario) e p. 104 (inglese).
// Esempio: Individuazione del magico (1 azione) come rituale → 10 minuti, nessuno slot.
// Test: test/rules/incantesimi/reg119_rituali_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg119Info = RuleInfo(code: 'REG119', folder: 'incantesimi', file: 'reg119_rituali', srdPage: 187);

/// Si può lanciare come rituale: etichetta Rituale e incantesimo preparato.
bool canCastAsRitual({required bool ritualTag, required bool prepared}) => ritualTag && prepared;

/// Minuti di lancio come rituale: tempo normale (0 per azione, azione bonus o reazione) + 10.
int ritualCastingMinutes(int normalMinutes) => normalMinutes + 10;
