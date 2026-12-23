// REG045 — Proprietà di padronanza: i valori calcolabili (cartella: equipaggiamento).
// Regola (solo chi ha un privilegio come Padronanza d'armi):
// - Colpo di striscio: se si manca, danni pari al modificatore usato per colpire (con
//   modificatore 0 o negativo non ci sono danni: DA-CONFERMARE);
// - Rovesciamento: tiro salvezza su Costituzione con CD 8 + modificatore usato + bonus di
//   competenza; se fallito, prono;
// - Spinta: fino a 10 piedi (3 m) in linea retta, solo creature Grandi o più piccole;
// - Lentezza: velocità −10 piedi, anche se colpita più volte (non si somma);
// - Doppio fendente e Graffio: un solo attacco in più per turno (danni: REG040).
// Fonte: SRD 5.2.1 p. 90 (inglese), "Mastery Properties".
// Esempio: Rovesciamento con FOR +3 e competenza +2 → CD 13.
// Test: test/rules/equipaggiamento/reg045_padronanze_test.dart. Solo Dart puro.
import '../base/explain.dart';
import '../base/rule_info.dart';
import '../carico/reg031_carico.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg045Info =
    RuleInfo(code: 'REG045', folder: 'equipaggiamento', file: 'reg045_padronanze', srdPage: 90);

/// Distanza massima della Spinta e riduzione della Lentezza, in piedi.
const int pushMaxFt = 10;
const int slowReductionFt = 10;

/// Colpo di striscio: danni quando l'attacco manca.
int grazeDamage(int abilityMod) => abilityMod > 0 ? abilityMod : 0;

/// Rovesciamento: CD del tiro salvezza su Costituzione.
Explained<int> toppleDc({required int abilityMod, required int proficiency}) => Explained.sum([
  const ExplainStep('base', 8),
  ExplainStep('mod.ability', abilityMod),
  ExplainStep('prof', proficiency),
]);

/// Spinta: piedi di spinta possibili per una creatura di taglia [size].
int pushDistanceFt(CreatureSize size) => size.index <= CreatureSize.large.index ? pushMaxFt : 0;

/// Lentezza: riduzione della velocità dopo [hits] colpi che hanno fatto danni.
int slowReduction(int hits) => hits > 0 ? slowReductionFt : 0;
