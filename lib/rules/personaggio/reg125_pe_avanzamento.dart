// REG125 — Punti esperienza e avanzamento (cartella: personaggio).
// Regola: raggiungi un livello quando i tuoi PE sono pari o superiori al valore della tabella
// (1: 0 · 2: 300 · 3: 900 · … · 20: 355.000). Oltre il 20° il DM può dare un talento ogni
// 30.000 PE sopra 355.000. Con la multiclasse conta il livello totale.
// Fonte: SRD 5.2.1 pp. 23-24 (inglese).
// Esempio: 6.500 PE → livello 5; 7.000 PE → livello 5, ne mancano 7.000 per il 6.
// Test: test/rules/personaggio/reg125_pe_avanzamento_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg125Info = RuleInfo(code: 'REG125', folder: 'personaggio', file: 'reg125_pe_avanzamento', srdPage: 23);

/// PE minimi per ogni livello (indice 0 = livello 1). Riga da correggere se la tabella cambia.
const List<int> xpThresholds = [
  0, 300, 900, 2700, 6500, 14000, 23000, 34000, 48000, 64000,
  85000, 100000, 120000, 140000, 165000, 195000, 225000, 265000, 305000, 355000,
];

/// PE minimi del livello [level] (1–20).
int xpForLevel(int level) {
  if (level < 1 || level > 20) throw RangeError.range(level, 1, 20, 'level');
  return xpThresholds[level - 1];
}

/// Livello raggiunto con [xp] PE.
int levelForXp(int xp) {
  var level = 1;
  for (var i = 0; i < xpThresholds.length; i++) {
    if (xp >= xpThresholds[i]) level = i + 1;
  }
  return level;
}

/// PE che mancano al prossimo livello (0 al 20°).
int xpToNextLevel(int xp) {
  final l = levelForXp(xp);
  return l >= 20 ? 0 : xpThresholds[l] - xp;
}

/// Talenti bonus oltre il 20° (solo se il DM usa questa opzione).
int bonusFeatsBeyond20(int xp) => xp <= 355000 ? 0 : (xp - 355000) ~/ 30000;
