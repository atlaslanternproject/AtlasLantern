// MOTORE DI BASE — caratteristiche, modificatori, bonus di competenza (D&D 2024).
// Verificato sull'SRD 5.2 (08/12/2026): modificatore = (punteggio − 10) / 2 per
// difetto; bonus di competenza +2 ai livelli 1–4, poi +1 ogni 4 livelli fino a +6.
// CD dei tiri salvezza (incantesimi e privilegi) = 8 + modificatore + competenza.
// Solo Dart puro.

/// Le sei caratteristiche come codici stabili (nomi visibili nelle traduzioni;
/// icone AST001–AST006).
enum Ability { str, dex, con, int_, wis, cha }

/// Punteggi ammessi dalle regole (1–30).
const int minAbilityScore = 1;
const int maxAbilityScore = 30;

/// Modificatore: 8 → −1, 10 → 0, 15 → +2, 20 → +5, 30 → +10.
int abilityModifier(int score) {
  if (score < minAbilityScore || score > maxAbilityScore) {
    throw RangeError.range(score, minAbilityScore, maxAbilityScore, 'score');
  }
  return ((score - 10) / 2).floor();
}

/// Bonus di competenza per livello del personaggio (1–20):
/// 1–4 +2 · 5–8 +3 · 9–12 +4 · 13–16 +5 · 17–20 +6.
int proficiencyBonus(int level) {
  if (level < 1 || level > 20) throw RangeError.range(level, 1, 20, 'level');
  return 2 + (level - 1) ~/ 4;
}

/// CD del tiro salvezza di un incantesimo o privilegio: 8 + mod. + competenza.
int saveDc({required int abilityMod, required int proficiency}) => 8 + abilityMod + proficiency;

/// Bonus di attacco con incantesimi: mod. + competenza.
int spellAttackBonus({required int abilityMod, required int proficiency}) =>
    abilityMod + proficiency;
