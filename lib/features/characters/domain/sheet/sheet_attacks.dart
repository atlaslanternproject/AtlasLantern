// SCHEDA — gli attacchi della vista Battaglia (31/12/2026, disegno "scheda-battaglia"): armi addosso
// (prima quelle impugnate), trucchetti che fanno danni e colpo senz'armi, con i numeri del livello
// salvato. Regole: per colpire REG011, caratteristica REG039, danni REG040, competenza REG146, arma
// pesante REG041, Arti marziali REG148, colpo senz'armi REG087, incantesimi REG056 e REG057,
// trucchetti REG059, armatura senza addestramento REG049; talento Tiro (rangedAttackBonus). Suppliche e
// altri talenti: battle_traits.dart. NON contati (la scheda lo scrive): padronanze e oggetti magici.
// Gli incantesimi che costano uno slot arrivano con "Lancia". Solo Dart puro.
import '../../../../compendium/domain/compendium_entry.dart';
import '../../../../rules/rules.dart';
import '../../../creation/domain/creation_catalog.dart';
import '../character.dart';
import '../character_scores.dart';
import '../worn_items.dart';
import 'battle_traits.dart';
import 'sheet_build.dart';
import 'sheet_casting.dart';
import 'sheet_numbers.dart';
import 'sheet_spells.dart';

enum AttackKind { weapon, cantrip, unarmed }

/// Perché il tiro ha svantaggio.
enum AttackTrouble { untrainedArmor, heavyWeapon }

class SheetAttack {
  const SheetAttack(this.kind, this.id, {this.entry, this.hit, this.dc, this.save, required this.damage, this.twoHands, this.times = 1, this.attacks = 1, this.extraRange = 0, this.extras = const [], this.wielded = false, this.trouble = const {}});
  final AttackKind kind;

  /// Riga dell'inventario, codice del trucchetto o "unarmed".
  final String id;
  final CompendiumEntry? entry;

  /// Bonus per colpire, oppure CD e caratteristica del tiro salvezza del bersaglio.
  final Explained<int>? hit;
  final Explained<int>? dc;
  final Ast? save;
  final AttackDamage damage;

  /// Arma versatile a due mani (REG040); null = un modo solo o lo scudo occupa l'altra mano.
  final AttackDamage? twoHands;

  /// Raggi: ognuno ha il suo tiro per colpire.
  final int times;

  /// Attacchi con l'azione Attacco (armi e colpo senz'armi).
  final int attacks;

  /// Piedi in più di gittata (Lancia occulta).
  final int extraRange;

  /// Suppliche e talenti che contano su questo attacco.
  final List<AttackExtra> extras;
  final bool wielded;
  final Set<AttackTrouble> trouble;
}

/// Suppliche e talenti che contano in Battaglia; l'arma del patto si sceglie fra le armi in mischia addosso.
BattleTraits battleTraits(Character c, CreationCatalog catalog) => BattleTraits(c, catalog, sheetClasses(c.base, catalog), melee: [
      for (final MapEntry(:key, :value) in c.play.items.entries)
        if (value.containerId == null && catalog.byId[value.ref]?.data['attackKind'] == 'melee') key,
    ]);

List<SheetAttack> sheetAttacks(Character c, CreationCatalog catalog, Map<String, SpellAction> actions) {
  final level = sheetLevel(c.base), classes = sheetClasses(c.base, catalog);
  if (level == null || classes.length != c.base.build.classes.length) return const [];
  final scores = finalAbilities(c.base), pb = proficiencyBonus(level), numbers = sheetNumbers(c, catalog);
  final str = abilityModifier(scores[Ast.str]!), dex = abilityModifier(scores[Ast.dex]!);
  final weapons = [...classes.first.data.weapons, for (final k in classes) for (final g in k.grants) ...g.weapons];
  final trained = {...classes.first.data.armor, for (final k in classes) for (final g in k.grants) ...g.armor};
  final untrained = numbers.armor != null && !trained.contains(numbers.armor!.data['armorCategory']);
  final trouble = {if (untrained) AttackTrouble.untrainedArmor};
  final ranged = [
    for (final f in sheetFeats(c.base, catalog))
      for (final e in ((f.data['effects'] as List?) ?? const []).whereType<Map>())
        if (e['code'] == 'rangedAttackBonus') ExplainStep('entry', (e['value'] as num).toInt(), detail: f.id),
  ];
  final rows = [for (final MapEntry(:key, :value) in c.play.items.entries) if (value.containerId == null && wearKind(value, (id) => catalog.byId[id]) == WearKind.weapon) (key, value)];
  final traits = battleTraits(c, catalog);
  Explained<int> hit(Ast a, int mod, int proficiency, [List<ExplainStep> more = const []]) =>
      Explained.sum([ExplainStep('ability', mod, detail: a.code), if (proficiency != 0) ExplainStep('proficiencyBonus', proficiency), ...more]);

  /// Dado di Arti marziali se vale impugnando [w]; null = no.
  String? martial(Iterable<Map> w) => martialArtsActive(wielded: w, armor: numbers.armor != null, shield: numbers.shield)
      ? classes.map((k) => martialArtsDie(k.data, k.level)).nonNulls.firstOrNull
      : null;

  /// I dadi a due mani di un'arma versatile; [die] = dado di Arti marziali, se vale.
  AttackDamage? twoHands(Map w, int mod, Dmg? type, [String? die]) {
    final dice = numbers.shield ? null : w['versatile'];
    return dice == null ? null : AttackDamage.of(die == null ? '$dice' : bestMartialDie('$dice', die), mod, type).atLeast(traits.twoHandedMinimum);
  }

  SheetAttack? weapon(String id, CompendiumEntry e, bool wielded) {
    final w = e.data, damage = w['damage'];
    if (damage is! Map) return null;
    final type = Dmg.byCode('${damage['type']}'), melee = w['attackKind'] == 'melee', pact = traits.isPactWeapon(id), prof = pact || isWeaponProficient(weapons, w) ? pb : 0;
    final properties = [for (final p in (w['properties'] as List?) ?? const []) p is Map ? p['id'] : p];
    final bothHands = properties.contains(twoHandedProperty);
    List<AttackExtra> extras(int mod) => traits.weaponExtras(
        pact: pact, melee: melee, heavyGrip: bothHands || (w['versatile'] != null && !numbers.shield), light: properties.contains(lightProperty), mod: mod);
    final attacks = pact ? traits.pactAttacks : traits.attacks;
    if (martial([w]) case final die? when !pact) {
      final a = martialWeapon(die: die, dice: '${damage['dice']}', strMod: str, dexMod: dex, proficiency: pb, proficient: prof != 0);
      return SheetAttack(AttackKind.weapon, id, entry: e, wielded: wielded, attacks: attacks, extras: extras(a.damage.modifier.value),
          hit: hit(a.ability, a.ability == Ast.dex ? dex : str, prof), damage: AttackDamage.of(a.damage.dice, a.damage.modifier.value, type), twoHands: twoHands(w, a.damage.modifier.value, type, die));
    }
    var a = weaponAbilities(melee: melee, finesse: properties.contains(finesseProperty), strMod: str, dexMod: dex).first, mod = a == Ast.dex ? dex : str;
    // Patto della lama: si può usare il Carisma, e si usa se è più alto.
    if (pact && traits.cha > mod) (a, mod) = (Ast.cha, traits.cha);
    final d = weaponDamage(dice: '${damage['dice']}', abilityMod: mod);
    final heavy = properties.contains(heavyProperty) && heavyWeaponDisadvantage(melee: melee, strScore: scores[Ast.str]!, dexScore: scores[Ast.dex]!);
    return SheetAttack(AttackKind.weapon, id, entry: e, wielded: wielded, attacks: attacks, extras: extras(mod),
        hit: hit(a, mod, prof, melee ? const [] : ranged),
        damage: AttackDamage.of(d.dice, d.modifier.value, type).atLeast(melee && bothHands ? traits.twoHandedMinimum : 1),
        twoHands: melee ? twoHands(w, mod, type) : null,
        trouble: {...trouble, if (heavy) AttackTrouble.heavyWeapon});
  }

  final castings = castingNumbers(c.base, catalog);
  SheetCasting? casting(SheetSpell s) => castings.where((k) => k.sources.any((x) => s.sources.any((y) => y.origin == x.origin && y.entryId == x.entryId))).firstOrNull ?? castings.firstOrNull;
  SheetAttack? cantrip(SheetSpell s) {
    final a = actions[s.id], k = casting(s);
    if (a == null || k == null || s.entry == null) return null;
    final plan = planSpellRoll(a, level), roll = plan.rolls.where((r) => r.spec.kind == SpellRollKind.damage).firstOrNull;
    if (roll == null || (a.attack == null && a.save == null)) return null;
    final mod = roll.dice.bonus + (roll.spec.addMod ? abilityModifier(scores[k.ability]!) : 0) + traits.cantripBonus(s.id);
    return SheetAttack(AttackKind.cantrip, s.id, entry: s.entry, extraRange: traits.cantripRange(s.id), extras: traits.cantripExtras(s.id, attack: a.attack != null),
        hit: a.attack == null ? null : k.attack,
        dc: a.attack == null ? k.dc : null,
        save: a.attack == null ? a.save : null,
        times: plan.instances,
        damage: AttackDamage(count: roll.dice.count, sides: roll.dice.sides, modifier: mod, type: roll.spec.damage));
  }

  final fist = martial(const []);
  return [
    for (final (id, i) in rows) if (isWorn(i)) ?weapon(id, catalog.byId[i.ref]!, true),
    for (final s in sheetSpells(c.base, catalog).of(SpellState.cantrip)) ?cantrip(s),
    for (final (id, i) in rows) if (!isWorn(i)) ?weapon(id, catalog.byId[i.ref]!, false),
    if (fist == null)
      SheetAttack(AttackKind.unarmed, 'unarmed', attacks: traits.attacks, extras: traits.unarmedExtras, hit: hit(Ast.str, str, pb), damage: AttackDamage(modifier: unarmedDamage(str), type: Dmg.bludgeoning), trouble: trouble)
    else
      () {
        final a = martialUnarmed(die: fist, strMod: str, dexMod: dex, proficiency: pb);
        return SheetAttack(AttackKind.unarmed, 'unarmed', attacks: traits.attacks, extras: traits.unarmedExtras, hit: hit(a.ability, a.ability == Ast.dex ? dex : str, pb), damage: AttackDamage.of(a.damage.dice, a.damage.modifier.value, Dmg.bludgeoning));
      }(),
  ];
}
