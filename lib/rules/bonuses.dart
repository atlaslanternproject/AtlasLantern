// MOTORE DI BASE — bonus di una scheda (D&D 2024), spiegati passaggio per passaggio.
// Verificato sull'SRD 5.2 (08/12/2026):
// - tiro salvezza = modificatore + competenza (se competente) + bonus (es. oggetti);
// - attacco con un'arma = modificatore (FOR in mischia, DES a distanza o accurata) +
//   competenza (se competente con l'arma);
// - Percezione passiva = 10 + bonus della prova di Saggezza (Percezione), quindi
//   anche gli oggetti che danno un bonus alle prove;
// - trucchetti: i dadi crescono con il LIVELLO DEL PERSONAGGIO (5, 11, 17), anche in
//   multiclasse; per Deflagrazione occulta sono i raggi.
// Solo Dart puro; codici dei passaggi tradotti a schermo.
import 'explain.dart';

/// Tiro salvezza: "+2 (car) + 3 (comp) + 2 (oggetti) = +7".
Explained<int> savingThrowBonus({
  required int abilityMod,
  required bool proficient,
  required int proficiency,
  int bonus = 0,
}) => Explained.sum([
  ExplainStep('mod.ability', abilityMod),
  if (proficient) ExplainStep('prof', proficiency),
  if (bonus != 0) ExplainStep('bonus', bonus),
]);

/// Attacco con un'arma.
Explained<int> weaponAttackBonus({
  required int abilityMod,
  required bool proficient,
  required int proficiency,
  int bonus = 0,
}) => savingThrowBonus(
  abilityMod: abilityMod,
  proficient: proficient,
  proficiency: proficiency,
  bonus: bonus,
);

/// Percezione passiva (10 + bonus della prova).
Explained<int> passivePerception({
  required int wisMod,
  required bool proficient,
  required int proficiency,
  int bonus = 0,
}) => Explained.sum([
  const ExplainStep('base', 10),
  ...savingThrowBonus(
    abilityMod: wisMod,
    proficient: proficient,
    proficiency: proficiency,
    bonus: bonus,
  ).steps,
]);

/// Livelli del personaggio in cui i trucchetti migliorano.
const List<int> cantripUpgradeLevels = [5, 11, 17];

/// Quante volte il trucchetto tira i suoi dadi (o quanti raggi): 1, 2, 3 o 4.
int cantripScale(int characterLevel) =>
    1 + cantripUpgradeLevels.where((l) => characterLevel >= l).length;
