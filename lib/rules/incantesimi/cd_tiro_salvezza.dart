// INCANTESIMI — CD del tiro salvezza di un incantesimo o privilegio (spostata da
// ability.dart il 09/12/2026). DA RIVEDERE ALLA TAPPA 9 (motore degli incantesimi):
// per ora nessun codice REG. CD = 8 + modificatore + competenza (SRD 5.2.1 p. 104).
// Esempio: Carisma +4, competenza +3 → CD 15. Solo Dart puro.

/// CD del tiro salvezza di un incantesimo o privilegio: 8 + mod. + competenza.
int saveDc({required int abilityMod, required int proficiency}) => 8 + abilityMod + proficiency;
