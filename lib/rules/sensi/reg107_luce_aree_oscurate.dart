// REG107 — Luce e aree oscurate (cartella: sensi).
// Regola: Luce intensa = si vede normalmente; Luce fioca = area Leggermente oscurata
// (svantaggio alle prove di Saggezza (Percezione) basate sulla vista); Oscurità = area
// Pesantemente oscurata (condizione Accecato quando provi a vedere qualcosa lì dentro).
// Fonte: SRD 5.2.1 p. 11 (inglese).
// Esempio: cercare un nemico nella penombra → svantaggio a Percezione.
// Test: test/rules/sensi/reg107_luce_aree_oscurate_test.dart. Solo Dart puro.
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg107Info = RuleInfo(code: 'REG107', folder: 'sensi', file: 'reg107_luce_aree_oscurate', srdPage: 11);

/// Livello di luce di un'area.
enum LightLevel { bright, dim, darkness }

/// Quanto un'area copre la vista.
enum Obscurity { none, light, heavy }

/// Luce → oscuramento (la nebbia o il fogliame si passano direttamente come Obscurity).
Obscurity obscurityOfLight(LightLevel light) => switch (light) {
      LightLevel.bright => Obscurity.none,
      LightLevel.dim => Obscurity.light,
      LightLevel.darkness => Obscurity.heavy,
    };

/// Svantaggio alle prove di Saggezza (Percezione) basate sulla vista.
bool sightPerceptionDisadvantage(Obscurity o) => o == Obscurity.light;

/// Accecato mentre provi a vedere qualcosa nell'area.
bool blindedWhenLooking(Obscurity o) => o == Obscurity.heavy;
