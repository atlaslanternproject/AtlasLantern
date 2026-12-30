// REG086 — Copertura (cartella: combattimento).
// Regola: mezza copertura +2 alla CA e ai tiri salvezza su Destrezza; tre quarti +5; totale: non puoi essere bersagliato direttamente. Vale solo se l'attacco arriva dall'altra parte; con più coperture conta solo la migliore (non si sommano). Il grado lo decide il DM.
// Fonte: SRD 5.2.1 p. 15 (inglese).
// Esempio: dietro una creatura (mezza) e un tronco (tre quarti) → +5.
// Test: test/rules/combattimento/reg086_copertura_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg086Info = RuleInfo(code: 'REG086', folder: 'combattimento', file: 'reg086_copertura', srdPage: 15);

/// Gradi di copertura, dal meno al più protettivo.
enum Cover { none, half, threeQuarters, total }

/// Copertura che conta fra più ostacoli: la più protettiva.
Cover bestCover(Iterable<Cover> covers) =>
    covers.fold(Cover.none, (a, b) => b.index > a.index ? b : a);

/// Bonus alla CA e ai tiri salvezza su Destrezza (null = non bersagliabile direttamente).
int? coverBonus(Cover c) => switch (c) {
      Cover.none => 0,
      Cover.half => 2,
      Cover.threeQuarters => 5,
      Cover.total => null,
    };
