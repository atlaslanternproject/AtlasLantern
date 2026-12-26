// REG067 — Trucchetti, incantesimi preparati e slot della classe (cartella: classi).
// Regola: la tabella della classe dice, per ogni livello, quanti trucchetti si conoscono,
//   quanti incantesimi si preparano e quanti slot ci sono per livello di incantesimo. Gli
//   incantatori completi arrivano al 9° livello di incantesimo, quelli a metà (Paladino,
//   Ranger) al 5°; la Magia del patto (Warlock) ha pochi slot, tutti dello stesso livello.
// Fonte: SRD 5.2.1 pp. 28-82 (inglese), tabelle delle classi; p. 23, "Gaining a Level".
// Esempio: Mago di 5° livello → 4 trucchetti, 9 preparati, slot 4/3/2; Warlock 5° → 2 slot di 3° livello.
// Dati: spellcasting della classe (class_data.dart).
// Test: test/rules/classi/reg067_incantesimi_classe_test.dart. Solo Dart puro.
import '../base/rule_info.dart';
import 'class_data.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg067Info = RuleInfo(code: 'REG067', folder: 'classi', file: 'reg067_incantesimi_classe', srdPage: 28);

int _at(List<int?>? l, int level) {
  if (level < 1 || level > 20) throw RangeError.range(level, 1, 20, 'level');
  return l?[level - 1] ?? 0;
}

/// Trucchetti conosciuti al livello (0 se la classe non ne ha).
int cantripsKnown(ClassData c, int level) => _at(c.spellcasting?.cantrips, level);

/// Incantesimi preparati al livello (0 se la classe non lancia incantesimi).
int preparedSpells(ClassData c, int level) => _at(c.spellcasting?.prepared, level);

/// Slot per livello di incantesimo: indice 0 = 1° livello … 8 = 9° (sempre 9 numeri).
/// Per la Magia del patto: tutti gli slot sono del livello indicato in [pactSlotLevel].
List<int> spellSlotsAt(ClassData c, int level) {
  final sc = c.spellcasting;
  final out = List<int>.filled(9, 0);
  if (sc == null) {
    _at(null, level);
    return out;
  }
  if (sc.kind == CasterKind.pact) {
    final n = _at(sc.pactSlots, level), l = _at(sc.slotLevel, level);
    if (l >= 1) out[l - 1] = n;
    return out;
  }
  _at(null, level);
  final row = sc.slots![level - 1];
  for (var i = 0; i < row.length; i++) {
    out[i] = row[i];
  }
  return out;
}

/// Livello degli slot della Magia del patto (0 se non è un warlock).
int pactSlotLevel(ClassData c, int level) => c.spellcasting?.kind == CasterKind.pact ? _at(c.spellcasting!.slotLevel, level) : 0;

/// Livello di incantesimo più alto con almeno uno slot (0 = nessuno).
int highestSpellLevel(ClassData c, int level) {
  final s = spellSlotsAt(c, level);
  for (var i = 8; i >= 0; i--) {
    if (s[i] > 0) return i + 1;
  }
  return 0;
}
