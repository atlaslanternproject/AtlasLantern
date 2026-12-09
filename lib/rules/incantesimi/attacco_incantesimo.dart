// INCANTESIMI — bonus di attacco con un incantesimo (spostato da ability.dart il
// 09/12/2026). DA RIVEDERE ALLA TAPPA 9: per ora nessun codice REG.
// Bonus = modificatore + competenza. Esempio: Carisma +4, competenza +3 → +7. Solo Dart puro.

/// Bonus di attacco con incantesimi: mod. + competenza.
int spellAttackBonus({required int abilityMod, required int proficiency}) =>
    abilityMod + proficiency;
