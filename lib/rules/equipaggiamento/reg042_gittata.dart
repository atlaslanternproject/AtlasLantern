// REG042 — Gittata di un'arma (cartella: equipaggiamento).
// Regola: entro la gittata normale → tiro normale; oltre la normale ma entro la lunga →
//   svantaggio; oltre la gittata lunga → non si può attaccare. Distanze in piedi (l'app
//   mostra i metri: 5 piedi = 1,5 m).
// Fonte: SRD 5.2.1 p. 90 (inglese), "Range".
// Esempio: Arco corto 80/320: bersaglio a 60 piedi → normale; a 100 → svantaggio; a 400 → no.
// Test: test/rules/equipaggiamento/reg042_gittata_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg042Info = RuleInfo(code: 'REG042', folder: 'equipaggiamento', file: 'reg042_gittata', srdPage: 90);

enum RangeBand { normal, long, outOfRange }

RangeBand rangeBand({required int distanceFt, required int normalFt, required int longFt}) =>
    distanceFt <= normalFt
        ? RangeBand.normal
        : distanceFt <= longFt
            ? RangeBand.long
            : RangeBand.outOfRange;
