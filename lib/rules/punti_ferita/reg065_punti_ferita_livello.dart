// REG065 — Punti ferita al 1° livello e a ogni livello (cartella: punti_ferita).
// Regola: al 1° livello i PF massimi sono il valore massimo del Dado Vita della classe più il
//   modificatore di Costituzione; a ogni livello dopo si tira il Dado Vita (o si prende il
//   valore fisso: metà del dado + 1) e si aggiunge il modificatore di Costituzione, minimo 1.
// Fonte: SRD 5.2.1 pp. 22-23 (inglese), "Level 1 Hit Points by Class" e "Fixed Hit Points by Class".
// Esempio: Barbaro (d12) con Costituzione +2 → 14 al 1° livello, +9 a ogni livello col valore fisso.
// Dati: data.hitDie della classe (class_data.dart).
// Test: test/rules/punti_ferita/reg065_punti_ferita_livello_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg065Info = RuleInfo(code: 'REG065', folder: 'punti_ferita', file: 'reg065_punti_ferita_livello', srdPage: 23);

void _checkDie(int hitDie) {
  if (!const {6, 8, 10, 12}.contains(hitDie)) throw ArgumentError.value(hitDie, 'hitDie');
}

/// PF massimi al 1° livello: valore massimo del Dado Vita + modificatore di Costituzione.
int firstLevelHitPoints(int hitDie, int conMod) {
  _checkDie(hitDie);
  return hitDie + conMod;
}

/// Valore fisso per livello al posto del tiro: metà del dado + 1 (d6 4, d8 5, d10 6, d12 7).
int fixedHitPointsPerLevel(int hitDie) {
  _checkDie(hitDie);
  return hitDie ~/ 2 + 1;
}

/// PF guadagnati salendo di livello: tiro (o valore fisso) + Costituzione, almeno 1.
int levelUpHitPoints(int dieResult, int conMod) {
  final total = dieResult + conMod;
  return total < 1 ? 1 : total;
}

/// PF massimi a [level] con il valore fisso a ogni livello dopo il 1°.
int fixedMaxHitPoints(int hitDie, int conMod, int level) {
  if (level < 1 || level > 20) throw RangeError.range(level, 1, 20, 'level');
  return firstLevelHitPoints(hitDie, conMod) + (level - 1) * levelUpHitPoints(fixedHitPointsPerLevel(hitDie), conMod);
}
