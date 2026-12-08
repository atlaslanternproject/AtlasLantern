// MOTORE DI BASE — prova con il d20 (D&D 2024): prove di caratteristica, tiri
// salvezza, tiri per colpire (verificato sull'SRD 5.2, glossario "D20 Test":
// tutto ciò che vale per le "D20 Tests" vale per tutti e tre).
// Totale = d20 tenuto + modificatore + competenza (se competente) + bonus/malus.
// Il caso entra da fuori (dadi già tirati): così nei test i numeri sono fissi.
// Solo Dart puro.
import 'advantage.dart';
import 'explain.dart';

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
  final int exhaustionLevel; // Indebolimento: −2 × livello ai d20 (conditions)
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

/// Totale spiegato a partire dai dadi già tirati.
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
