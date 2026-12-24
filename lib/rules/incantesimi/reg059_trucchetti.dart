// REG059 — Trucchetti che crescono con il livello (cartella: incantesimi).
// Regola: se un trucchetto aumenta di potenza ("Cantrip Upgrade"), l'aumento arriva ai
//   livelli 5, 11 e 17 del PERSONAGGIO (livello totale, anche in multiclasse), salvo che
//   l'incantesimo dica diversamente. Quanto aumenta (dadi o raggi) lo dice ogni incantesimo:
//   i dati stanno nel pacchetto spell_actions (cantrip). REG dal 24/12/2026.
// Fonte: SRD 5.2.1 p. 25 (inglese, "Multiclassing" > "Cantrips") e la sezione "Cantrip
//   Upgrade" di ogni trucchetto (es. Fire Bolt: 1d10 → 2d10 al 5º, 3d10 all'11º, 4d10 al 17º).
// Esempio: livello 5 → 2 volte i dadi (o 2 raggi).
// Test: test/rules/incantesimi/reg059_trucchetti_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg059Info = RuleInfo(code: 'REG059', folder: 'incantesimi', file: 'reg059_trucchetti', srdPage: 25);

/// Livelli del personaggio in cui i trucchetti migliorano.
const List<int> cantripUpgradeLevels = [5, 11, 17];

/// Quante volte il trucchetto tira i suoi dadi (o quanti raggi): 1, 2, 3 o 4.
int cantripScale(int characterLevel) => 1 + cantripUpgradeLevels.where((l) => characterLevel >= l).length;
