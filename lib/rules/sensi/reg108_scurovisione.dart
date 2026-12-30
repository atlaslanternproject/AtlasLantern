// REG108 — Scurovisione (cartella: sensi).
// Regola: entro la gittata della scurovisione vedi la Luce fioca come Luce intensa e
// l'Oscurità come Luce fioca (in Oscurità solo toni di grigio). Oltre la gittata, niente cambia.
// Fonte: SRD 5.2.1 p. 180 (inglese).
// Esempio: scurovisione 18 m (60 piedi), bersaglio al buio a 9 m → per te è Luce fioca.
// Test: test/rules/sensi/reg108_scurovisione_test.dart. Solo Dart puro.
import '../base/rule_info.dart';
import 'reg107_luce_aree_oscurate.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg108Info = RuleInfo(code: 'REG108', folder: 'sensi', file: 'reg108_scurovisione', srdPage: 180);

/// Luce come la percepisce chi ha scurovisione [darkvisionFt] (0 = nessuna)
/// guardando a [distanceFt] piedi. L'oscurità magica può fare eccezione: lo dice l'effetto.
LightLevel lightWithDarkvision(LightLevel actual, {required int darkvisionFt, required int distanceFt}) {
  if (darkvisionFt <= 0 || distanceFt > darkvisionFt) return actual;
  return switch (actual) {
    LightLevel.bright => LightLevel.bright,
    LightLevel.dim => LightLevel.bright,
    LightLevel.darkness => LightLevel.dim,
  };
}

/// Vedi solo in toni di grigio (Oscurità vista con la scurovisione).
bool seesOnlyGray(LightLevel actual, {required int darkvisionFt, required int distanceFt}) =>
    actual == LightLevel.darkness && darkvisionFt > 0 && distanceFt <= darkvisionFt;
