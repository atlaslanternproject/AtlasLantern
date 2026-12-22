// REG032 — Contenitori (cartella: carico).
// Regola: gli oggetti stanno dentro i contenitori; ognuno ha la sua capacità (dati SRD, es. Zaino
//   30 libbre). Se il contenuto la supera: avviso.
// Fonte: SRD 5.2.1 p. 94 (inglese).
// Esempio: zaino da 30 libbre con 32 libbre dentro → avviso.
// Test: test/rules/carico/reg032_contenitori_test.dart. Solo Dart puro.
import '../base/rule_info.dart';
import '../scheda/reg025_controlli_scheda.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg032Info = RuleInfo(code: 'REG032', folder: 'carico', file: 'reg032_contenitori', srdPage: 94);

/// Peso del contenuto di un contenitore (libbre).
double containerContentsLb(Iterable<double> itemWeightsLb) => itemWeightsLb.fold<double>(0, (a, b) => a + b);

/// Avviso se il contenuto supera la capacità del contenitore ([capacityLb] dai dati).
RuleNotice? checkContainer(String containerId, {required double capacityLb, required double contentsLb}) =>
    contentsLb > capacityLb
        ? RuleNotice('container_full:$containerId', NoticeKind.choice, sheet: contentsLb, rules: capacityLb)
        : null;
