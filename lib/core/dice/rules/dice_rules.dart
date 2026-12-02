// Base comune delle regole di un dado (minimo, massimo, critico, fallimento).
// Dadi: modulo da riordinare nel "Riordino dadi" (qui solo commenti).
abstract class DiceRules {
  const DiceRules();
  /// Valore massimo del dado
  int get maxValue;
  /// Valore minimo del dado
  int get minValue;
  /// Valore che rappresenta un critico
  int get criticalValue;
  /// Valore che rappresenta un fallimento critico
  int get failureValue;
}