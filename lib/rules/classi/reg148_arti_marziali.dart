// REG148 — Arti marziali (cartella: classi).
// Regola: chi ha il privilegio Arti marziali, finché è senz'armi o impugna solo armi da monaco, non
//   indossa armature e non impugna uno scudo: può usare la Destrezza al posto della Forza per
//   colpire e per i danni di colpi senz'armi e armi da monaco, e per la CD di afferrare e spingere;
//   può tirare il dado di Arti marziali al posto dei danni normali; può fare un colpo senz'armi
//   come azione bonus. Armi da monaco: da mischia semplici, e da mischia da guerra con Leggera.
// Fonte: SRD 5.2.1 p. 50 (inglese), Monk → "Martial Arts"; colpo senz'armi p. 190 (REG087).
// Esempio: 1° livello, FOR +1, DES +3, competenza +2 → colpo senz'armi +5, 1d6 + 3, CD 13;
//   randello (1d4) → +5, 1d6 + 3; con lo scudo → +3, 1d4 + 1.
// Dati: colonna `martialArts` della classe (20 valori). Nessuna classe è citata per nome.
// Scelte: tra le due caratteristiche e i due dadi si propone il più alto; chi gioca può cambiare.
// Test: test/rules/classi/reg148_arti_marziali_test.dart. Solo Dart puro.
import '../base/explain.dart';
import '../base/rule_info.dart';
import '../caratteristiche/ast.dart';
import '../combattimento/reg087_colpo_senz_armi.dart';
import '../equipaggiamento/reg039_caratteristica_arma.dart';
import '../equipaggiamento/reg040_danni_arma.dart';
import '../equipaggiamento/reg146_competenza_armi.dart';
import 'class_data.dart';

/// Scheda della regola (revisione e controlli).
const RuleInfo reg148Info = RuleInfo(code: 'REG148', folder: 'classi', file: 'reg148_arti_marziali', srdPage: 50);

/// Codice della colonna della classe con il dado.
const String martialArtsColumn = 'martialArts';

/// Dado di Arti marziali al [level] della classe ("1d6"); null = la classe non ha il privilegio.
String? martialArtsDie(ClassData cls, int level) {
  final values = cls.column(martialArtsColumn)?.values;
  return values == null || level < 1 || level > values.length ? null : values[level - 1] as String?;
}

/// Arma da monaco? [weapon] = dati dell'arma nel compendio.
bool isMonkWeapon(Map weapon) =>
    weapon['attackKind'] == 'melee' && isWeaponProficient(const ['simple', 'martialLight'], weapon);

/// I benefici valgono adesso? [wielded] = dati delle armi impugnate (vuoto = senz'armi).
bool martialArtsActive({required Iterable<Map> wielded, required bool armor, required bool shield}) =>
    !armor && !shield && wielded.every(isMonkWeapon);

/// Il dado con la media più alta fra [normal] e [martial]; a parità resta quello normale.
String bestMartialDie(String normal, String martial) => _average(martial) > _average(normal) ? martial : normal;

/// Media di "2d6" o di un numero fisso ("1").
double _average(String dice) {
  final parts = dice.split('d');
  final count = int.tryParse(parts.first) ?? 0;
  return parts.length == 1 ? count.toDouble() : count * ((int.tryParse(parts.last) ?? 0) + 1) / 2;
}

/// Un attacco: caratteristica proposta, bonus per colpire spiegato, dado e parte fissa.
class MartialAttack {
  const MartialAttack({required this.ability, required this.hit, required this.damage});
  final Ast ability;
  final Explained<int> hit;
  final WeaponDamage damage;
}

/// Colpo senz'armi con Arti marziali: il dado al posto dell'1 fisso.
class MartialUnarmed extends MartialAttack {
  const MartialUnarmed({required super.ability, required super.hit, required super.damage, required this.saveDc});

  /// CD del tiro salvezza contro afferrare e spingere.
  final Explained<int> saveDc;

  /// Si può fare anche come azione bonus.
  bool get bonusAction => true;
}

Ast _best(int strMod, int dexMod) => weaponAbilities(melee: true, finesse: true, strMod: strMod, dexMod: dexMod).first;

Explained<int> _hit(Ast ability, int mod, int proficiency) => Explained.sum([
      ExplainStep('mod.ability', mod, detail: ability.name),
      ExplainStep('prof', proficiency),
    ]);

/// Colpo senz'armi con il dado [die]. Solo se [martialArtsActive].
MartialUnarmed martialUnarmed({required String die, required int strMod, required int dexMod, required int proficiency}) {
  final ability = _best(strMod, dexMod), mod = ability == Ast.dex ? dexMod : strMod;
  return MartialUnarmed(
    ability: ability,
    hit: _hit(ability, mod, proficiency),
    damage: weaponDamage(dice: die, abilityMod: mod),
    saveDc: Explained.sum([const ExplainStep('base', unarmedDcBase), ..._hit(ability, mod, proficiency).steps]),
  );
}

/// Attacco con un'arma da monaco che di solito fa [dice]. Solo se [martialArtsActive].
/// [proficient] = competente nell'arma; [extraAttack] = attacco in più di un'arma leggera (REG040).
MartialAttack martialWeapon({
  required String die,
  required String dice,
  required int strMod,
  required int dexMod,
  required int proficiency,
  bool proficient = true,
  bool extraAttack = false,
}) {
  final ability = _best(strMod, dexMod), mod = ability == Ast.dex ? dexMod : strMod;
  return MartialAttack(
    ability: ability,
    hit: _hit(ability, mod, proficient ? proficiency : 0),
    damage: weaponDamage(dice: bestMartialDie(dice, die), abilityMod: mod, extraAttack: extraAttack),
  );
}
