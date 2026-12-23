// REG052 — Talenti ripetibili (cartella: origini).
// Regola: un talento si prende una volta sola, salvo che la sua descrizione dica
//   "Ripetibile". Iniziato alla magia si ripete solo con una lista di incantesimi diversa.
// Fonte: SRD 5.2.1 p. 87 (inglese), "Parts of a Feat" → Repeatable; Magic Initiate.
// Esempio: Allerta già preso → no; Abile già preso → sì; Iniziato alla magia già preso
//   con "cleric" → sì con "wizard", no con "cleric".
// Dati: data.repeatable e data.repeatRule ('differentSpellList') delle voci TLN.
// Test: test/rules/origini/reg052_talenti_ripetibili_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg052Info = RuleInfo(code: 'REG052', folder: 'origini', file: 'reg052_talenti_ripetibili', srdPage: 87);

/// Regola di ripetizione di Iniziato alla magia: ogni volta una lista diversa.
const String differentSpellList = 'differentSpellList';

/// Si può prendere (di nuovo) il talento? [chosenLists] = liste già scelte con questo
/// talento; [newList] = lista scelta ora (serve solo con [differentSpellList]).
bool canTakeFeat({
  required bool repeatable,
  required int timesTaken,
  String? repeatRule,
  Iterable<String> chosenLists = const [],
  String? newList,
}) {
  if (timesTaken == 0) return true;
  if (!repeatable) return false;
  if (repeatRule == differentSpellList) return newList != null && !chosenLists.contains(newList);
  return true;
}
