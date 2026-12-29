// REG126 — Iniziare a livelli superiori (cartella: personaggio).
// Regola: si crea il personaggio con i passi normali più l'avanzamento; si parte con i PE minimi
// del livello. Guida per il DM sull'equipaggiamento: 2–4 normale; 5–10 500 mo + 1d10 × 25 mo;
// 11–16 5.000 mo + 1d10 × 250 mo; 17–20 20.000 mo + 1d10 × 250 mo (sempre più quello normale).
// Fonte: SRD 5.2.1 p. 24 (inglese).
// Esempio: livello 10 → 64.000 PE e 500 mo + 1d10 × 25 mo.
// Test: test/rules/personaggio/reg126_livelli_superiori_test.dart. Solo Dart puro.
import '../base/rule_info.dart';
import 'reg125_pe_avanzamento.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg126Info = RuleInfo(code: 'REG126', folder: 'personaggio', file: 'reg126_livelli_superiori', srdPage: 24);

/// PE di partenza al livello [level].
int startingXp(int level) => xpForLevel(level);

/// Monete extra di partenza (mo): base fissa + 1d10 × moltiplicatore. Solo guida: decide il DM.
({int baseGp, int perD10Gp}) startingGoldBonus(int level) {
  if (level >= 17) return (baseGp: 20000, perD10Gp: 250);
  if (level >= 11) return (baseGp: 5000, perD10Gp: 250);
  if (level >= 5) return (baseGp: 500, perD10Gp: 25);
  return (baseGp: 0, perD10Gp: 0);
}

/// Monete extra con il risultato del d10 già tirato.
int startingGoldWithRoll(int level, int d10) {
  final g = startingGoldBonus(level);
  return g.baseGp + d10 * g.perD10Gp;
}
