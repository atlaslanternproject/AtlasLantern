// REG127 — Multiclasse (cartella: personaggio).
// Regola: per prendere una classe nuova servono almeno 13 nella caratteristica primaria della
// nuova classe e di quelle che hai. PE, bonus di competenza e trucchetti seguono il livello totale.
// Slot: tutti i livelli di Bardo, Chierico, Druido, Mago, Stregone + metà (per eccesso) di
// Paladino e Ranger → riga della tabella dell'incantatore multiclasse. Il Warlock (Magia del patto)
// tiene i suoi slot a parte. Solo regole e calcoli: le scelte restano al giocatore e al DM.
// Fonte: SRD 5.2.1 pp. 24-26 (inglese).
// Esempio: Ranger 4 / Stregone 3 → livello incantatore 5 → slot 4, 3, 2.
// Test: test/rules/personaggio/reg127_multiclasse_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg127Info = RuleInfo(code: 'REG127', folder: 'personaggio', file: 'reg127_multiclasse', srdPage: 24);

/// Punteggio minimo nelle caratteristiche primarie.
const int multiclassMinScore = 13;

/// Classi che contano per intero e a metà (identificativi delle classi SRD).
/// DA-CONFERMARE: incantatori a un terzo (sottoclassi private) non sono nell'SRD 5.2.1.
const Set<String> fullCasterClasses = {'bard', 'cleric', 'druid', 'sorcerer', 'wizard'};
const Set<String> halfCasterClasses = {'paladin', 'ranger'};

/// [options]: per ogni classe, le alternative di caratteristiche primarie (basta soddisfarne una
/// tutta intera), es. Guerriero [{str},{dex}], Monaco [{dex,wis}]. [scores]: 'str' → 15…
bool meetsPrimary(Map<String, int> scores, List<Set<String>> options) =>
    options.any((set) => set.every((a) => (scores[a] ?? 0) >= multiclassMinScore));

/// Prerequisiti per tutte le classi (attuali + nuova).
bool meetsMulticlassPrerequisites(Map<String, int> scores, List<List<Set<String>>> classes) =>
    classes.every((c) => meetsPrimary(scores, c));

/// Livello da incantatore multiclasse: livelli pieni + metà per eccesso dei mezzi incantatori.
int multiclassCasterLevel(Map<String, int> classLevels) {
  var total = 0;
  classLevels.forEach((cls, lvl) {
    if (fullCasterClasses.contains(cls)) total += lvl;
    if (halfCasterClasses.contains(cls)) total += (lvl + 1) ~/ 2;
  });
  return total > 20 ? 20 : total;
}

/// Tabella dell'incantatore multiclasse (indice 0 = livello 1; slot dal 1° al 9°).
const List<List<int>> multiclassSlotTable = [
  [2], [3], [4, 2], [4, 3], [4, 3, 2], [4, 3, 3], [4, 3, 3, 1], [4, 3, 3, 2],
  [4, 3, 3, 3, 1], [4, 3, 3, 3, 2], [4, 3, 3, 3, 2, 1], [4, 3, 3, 3, 2, 1],
  [4, 3, 3, 3, 2, 1, 1], [4, 3, 3, 3, 2, 1, 1], [4, 3, 3, 3, 2, 1, 1, 1], [4, 3, 3, 3, 2, 1, 1, 1],
  [4, 3, 3, 3, 2, 1, 1, 1, 1], [4, 3, 3, 3, 3, 1, 1, 1, 1], [4, 3, 3, 3, 3, 2, 1, 1, 1],
  [4, 3, 3, 3, 3, 2, 2, 1, 1],
];

/// Slot per livello d'incantesimo (lista vuota con livello 0).
List<int> multiclassSlots(int casterLevel) =>
    casterLevel < 1 ? const [] : multiclassSlotTable[(casterLevel > 20 ? 20 : casterLevel) - 1];

/// Livello totale del personaggio (per PE, bonus di competenza e trucchetti).
int totalCharacterLevel(Map<String, int> classLevels) => classLevels.values.fold(0, (a, b) => a + b);
