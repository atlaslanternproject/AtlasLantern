// REG063 — Soffio del dragonide (cartella: specie).
// Regola: tiro salvezza su Destrezza con CD 8 + modificatore di Costituzione + bonus di
//   competenza (stessa formula della CD degli incantesimi, REG057, con la Costituzione); 1d10
//   danni del tipo della Discendenza draconica, metà con il tiro salvezza riuscito; i dadi
//   crescono ai livelli 5 (2d10), 11 (3d10) e 17 (4d10), come i trucchetti (REG059).
//   La stessa Discendenza dà resistenza a quel tipo di danno.
// Fonte: SRD 5.2.1 p. 84 (inglese), Dragonborn → Breath Weapon, Damage Resistance.
// Esempio: Costituzione +2 al 5º livello (competenza +3) → CD 13, 2d10; drago rosso → fuoco.
// Dati: tratto "breathWeapon" (dice, save, dcAbility) e options[].damage (species_data.dart).
// Test: test/rules/specie/reg063_soffio_test.dart. Solo Dart puro.
import '../base/rule_info.dart';
import '../caratteristiche/reg003_bonus_competenza.dart';
import '../danni/dmg.dart';
import '../incantesimi/reg057_cd_tiro_salvezza.dart';
import '../incantesimi/reg059_trucchetti.dart';
import 'species_data.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg063Info = RuleInfo(code: 'REG063', folder: 'specie', file: 'reg063_soffio', srdPage: 84);

/// CD del Soffio: 8 + modificatore di Costituzione + bonus di competenza.
int breathWeaponDc({required int conMod, required int level}) => saveDc(abilityMod: conMod, proficiency: proficiencyBonus(level));

/// Numero di d10 al livello [level] (1, 2, 3 o 4).
int breathWeaponDice(int level) => cantripScale(level);

/// Tipo di danno dato dalla discendenza scelta ([option], es. "red"); null se manca.
Dmg? ancestryDamage(SpeciesData s, String? option) => Dmg.byCode(s.option(option)?.raw['damage'] as String?);

/// Resistenze date dalla specie: fisse (Nano), dalla discendenza (Dragonide) o dal retaggio (Tiefling).
Set<Dmg> speciesResistances(SpeciesData s, {String? option}) {
  final codes = [
    for (final t in s.traits) t.raw['resist'] == 'choice' ? s.option(option)?.raw['damage'] : t.raw['resist'],
    s.option(option)?.raw['resist'],
  ];
  return {for (final c in codes) ?Dmg.byCode(c as String?)};
}
