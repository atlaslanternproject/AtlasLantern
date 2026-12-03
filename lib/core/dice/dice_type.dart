// Tipi di dado (identificativi stabili: d3, d4, ..., d100) e numero di facce.
// Il numero di facce è scritto SOLO qui (lo usano il tiro automatico e il dado fisico).
enum DiceType {
  d3,
  d4,
  d6,
  d8,
  d10,
  d12,
  d20,
  d100,
}

extension DiceTypeSides on DiceType {
  /// Numero di facce = valore massimo del dado (il minimo è sempre 1).
  int get sides => switch (this) {
        DiceType.d3 => 3,
        DiceType.d4 => 4,
        DiceType.d6 => 6,
        DiceType.d8 => 8,
        DiceType.d10 => 10,
        DiceType.d12 => 12,
        DiceType.d20 => 20,
        DiceType.d100 => 100,
      };
}
