// REG130 — Maestria (cartella: personaggio).
// Regola: in una prova con un'abilità in cui hai Maestria il bonus di competenza raddoppia
// (salvo sia già raddoppiato da un altro privilegio). La Maestria si prende in un'abilità in cui
// sei competente, e non due volte nella stessa.
// Fonte: SRD 5.2.1 p. 182 (inglese).
// Esempio: Destrezza +3, competenza +2 con Maestria in Furtività → +3 + 4 = +7.
// Test: test/rules/personaggio/reg130_maestria_test.dart. Solo Dart puro.
import '../base/explain.dart';
import '../base/rule_info.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg130Info = RuleInfo(code: 'REG130', folder: 'personaggio', file: 'reg130_maestria', srdPage: 182);

/// Bonus di una prova di abilità: modificatore + competenza (doppia con Maestria).
/// Maestria senza competenza non vale (non si può avere).
Explained<int> skillCheckBonus(int abilityMod, int proficiencyBonus, {bool proficient = false, bool expertise = false}) {
  final prof = !proficient ? 0 : (expertise ? proficiencyBonus * 2 : proficiencyBonus);
  return Explained.sum([
    ExplainStep('mod.ability', abilityMod),
    ExplainStep('prof', prof, detail: expertise && proficient ? 'expertise' : null),
  ]);
}

/// Si può prendere la Maestria in quest'abilità?
bool canGainExpertise({required bool proficient, required bool alreadyExpert}) => proficient && !alreadyExpert;
