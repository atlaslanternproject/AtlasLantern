// REG007 — Test d20 (prova, tiro salvezza, attacco) (cartella: tiri).
// Regola: totale = d20 tenuto + modificatore + competenza (se competente) + bonus − 2 ×
//   Indebolimento.
// Fonte: SRD 5.2.1 p. 181 (inglese).
// Esempio: d20 14, mod. +3, competenza +2 → 19.
// Test: test/rules/tiri/reg007_test_d20_test.dart. Solo Dart puro.
import '../base/explain.dart';
import '../base/rule_info.dart';
import 'reg004_vantaggio_svantaggio.dart';
import 'reg005_dado_tenuto.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg007Info = RuleInfo(code: 'REG007', folder: 'tiri', file: 'reg007_test_d20', srdPage: 181);

enum D20TestKind { check, save, attack }

class D20TestInput {
  const D20TestInput({
    required this.kind,
    this.abilityMod = 0,
    this.proficiency = 0,
    this.bonus = 0,
    this.exhaustionLevel = 0,
    this.mode = RollMode.normal,
  });

  final D20TestKind kind;
  final int abilityMod;
  final int proficiency; // 0 se non competente
  final int bonus; // altri bonus e malus già sommati
  final int exhaustionLevel; // Indebolimento: −2 × livello ai d20 (REG016)
  final RollMode mode;
}

class D20TestRoll {
  const D20TestRoll({required this.dice, required this.kept, required this.total, required this.mode});

  /// Tutti i d20 tirati (uno, o due con vantaggio/svantaggio).
  final List<int> dice;

  /// Il d20 tenuto (il "naturale").
  final int kept;
  final Explained<int> total;
  final RollMode mode;
}

/// Totale spiegato a partire dai dadi già tirati (il caso entra da fuori: nei test i
/// numeri sono fissi).
D20TestRoll resolveD20Test(D20TestInput input, List<int> dice) {
  for (final d in dice) {
    if (d < 1 || d > 20) throw RangeError.range(d, 1, 20, 'd20');
  }
  final kept = keptD20(input.mode, dice);
  final total = Explained.sum([
    ExplainStep('die.d20', kept),
    ExplainStep('mod.ability', input.abilityMod),
    ExplainStep('prof', input.proficiency),
    ExplainStep('bonus', input.bonus),
    ExplainStep('exhaustion', -2 * input.exhaustionLevel),
  ]);
  return D20TestRoll(dice: List.unmodifiable(dice), kept: kept, total: total, mode: input.mode);
}
