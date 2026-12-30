// CREAZIONE — i numeri di un'arma o di un incantesimo al 1° livello ("+5 per colpire, 2d6 + 3"),
// per le tre mosse dei Personaggi pronti (30/12/2026): li calcola l'app, mai scritti nei testi.
// - arma: caratteristica REG039, competenza REG146, per colpire REG011, danni REG040;
// - incantesimo: dati di tiro (spell_action), per colpire REG056, CD REG057.
// - Arti marziali (REG148): se la classe ha il privilegio e la CA mostrata non usa armatura né
//   scudo, armi da monaco e colpo senz'armi ([unarmedNumbers]) con la caratteristica e il dado migliori.
// Solo Dart puro.
import '../../../rules/rules.dart';
import 'creation_choices.dart';
import 'creation_numbers.dart';
import 'creation_view.dart';

class MoveNumbers {
  const MoveNumbers({this.hit, this.dc, this.save, this.dice, this.modifier = 0, this.damage, this.heal = false});

  /// Bonus per colpire, oppure CD e caratteristica del tiro salvezza (AST…).
  final int? hit;
  final int? dc;
  final String? save;

  /// Dadi e parte fissa; [damage] = tipo di danno (DMG…), null se si sceglie o se è una cura.
  final String? dice;
  final int modifier;
  final String? damage;
  final bool heal;
}

/// Dado di Arti marziali se i benefici valgono con [wielded] in mano; null = no.
String? _martialDie(CreationView v, {required Iterable<Map> wielded}) {
  final die = v.classData == null ? null : martialArtsDie(v.classData!, creationLevel);
  if (die == null) return null;
  final worn = creationArmorKinds(v);
  final active = martialArtsActive(wielded: wielded, armor: worn.any((k) => k != 'shield'), shield: worn.contains('shield'));
  return active ? die : null;
}

MoveNumbers _martial(MartialAttack a, String type) =>
    MoveNumbers(hit: a.hit.value, dice: a.damage.dice, modifier: a.damage.modifier.value, damage: type);

/// Il colpo senz'armi di chi ha Arti marziali (anche come azione bonus); null per gli altri.
MoveNumbers? unarmedNumbers(CreationView v) {
  if (v.scores.length != Ast.values.length) return null;
  final die = _martialDie(v, wielded: const []);
  if (die == null) return null;
  int mod(Ast a) => abilityModifier(v.scores[a.code]!);
  return _martial(
    martialUnarmed(die: die, strMod: mod(Ast.str), dexMod: mod(Ast.dex), proficiency: proficiencyBonus(creationLevel)),
    Dmg.bludgeoning.code,
  );
}

/// Numeri della voce [id] (WPN…, SPL…, CAN…); null = niente da mostrare.
MoveNumbers? moveNumbers(CreationView v, String id) {
  final cls = v.classData;
  if (cls == null || v.scores.length != Ast.values.length) return null;
  int mod(Ast a) => abilityModifier(v.scores[a.code]!);
  final proficiency = proficiencyBonus(creationLevel);

  if (v.catalog.entry(id, 'weapon')?.data case final w?) {
    final trained = [...cls.weapons, for (final g in classGrantsNow(v.draft, cls)) ...g.weapons];
    final damage = w['damage']! as Map;
    final proficient = isWeaponProficient(trained, w);
    if (_martialDie(v, wielded: [w]) case final die?) {
      return _martial(
        martialWeapon(die: die, dice: '${damage['dice']}', strMod: mod(Ast.str), dexMod: mod(Ast.dex), proficiency: proficiency, proficient: proficient),
        '${damage['type']}',
      );
    }
    final ability = weaponAbilities(
      melee: w['attackKind'] == 'melee',
      finesse: ((w['properties'] as List?) ?? const []).contains(finesseProperty),
      strMod: mod(Ast.str),
      dexMod: mod(Ast.dex),
    ).first;
    final roll = weaponDamage(dice: '${damage['dice']}', abilityMod: mod(ability));
    return MoveNumbers(
      hit: weaponAttackBonus(abilityMod: mod(ability), proficient: proficient, proficiency: proficiency).value,
      dice: roll.dice,
      modifier: roll.modifier.value,
      damage: '${damage['type']}',
    );
  }

  final data = v.catalog.ofType('spell_action').where((e) => e.data['spell'] == id).firstOrNull?.data;
  final action = data == null ? null : SpellAction.fromData(data);
  final caster = Ast.byCode((v.cls!.data['spellcasting'] as Map?)?['ability'] as String?);
  if (action == null || caster == null) return null;
  final roll = action.rolls.where((r) => r.kind != SpellRollKind.bonus).firstOrNull;
  if (roll == null && action.save == null) return null;
  return MoveNumbers(
    hit: action.attack == null ? null : spellAttackBonus(abilityMod: mod(caster), proficiency: proficiency),
    dc: action.save == null ? null : saveDc(abilityMod: mod(caster), proficiency: proficiency),
    save: action.save?.code,
    dice: roll?.dice.toString(),
    modifier: roll?.addMod ?? false ? mod(caster) : 0,
    damage: roll?.damage?.code,
    heal: roll?.kind == SpellRollKind.heal,
  );
}
