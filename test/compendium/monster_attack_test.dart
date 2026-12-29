// Attacchi dei mostri letti dal testo (Parte 4, 29/12/2026): IT ed EN, "più"/"plus", alternative,
// tiri salvezza, danni fissi. Se fallisce: lib/compendium/domain/monster_attack.dart.
import 'package:atlaslantern_flutter/compendium/domain/monster_attack.dart';
import 'package:atlaslantern_flutter/rules/danni/dmg.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('italiano: bonus, due tipi di danno', () {
    final a = parseMonsterAttack('Tiro per colpire in mischia: +5, portata 1,5 m. Colpito: 6 (1d6 + 3) danni perforanti più 7 (2d6) danni da veleno.')!;
    expect(a.bonus, 5);
    expect(a.damage.map((d) => (d.count, d.sides, d.modifier, d.type)), [(1, 6, 3, Dmg.piercing), (2, 6, 0, Dmg.poison)]);
    expect(a.hasAlternative, isFalse);
  });
  test('inglese e alternativa', () {
    final a = parseMonsterAttack('Melee Attack Roll: +6, reach 5 ft. Hit: 8 (1d8 + 4) Piercing damage, or 6 (1d4 + 4) Piercing damage if the swarm is Bloodied, plus 10 (3d6) Poison damage.')!;
    expect(a.bonus, 6);
    expect(a.damage.single.sides, 8);
    expect(a.hasAlternative, isTrue);
    final it = parseMonsterAttack('Tiro per colpire in mischia: +6, portata 1,5 m. Colpito: 8 (1d8 + 4) danni perforanti, o 6 (1d4 + 4) danni perforanti se la colonia è sanguinante, più 10 (3d6) danni da veleno.')!;
    expect(it.damage.single.sides, 8);
    expect(it.hasAlternative, isTrue);
  });
  test('tiro salvezza: i dadi del fallimento; danno fisso; niente da tirare', () {
    final s = parseMonsterAttack('Dexterity Saving Throw: DC 11. Failure: 7 (2d6) Acid damage. Success: Half damage.')!;
    expect(s.bonus, isNull);
    expect(s.damage.single.type, Dmg.acid);
    final f = parseMonsterAttack('Melee Attack Roll: +5, reach 5 ft. Hit: 1 Piercing damage.')!;
    expect(f.bonus, 5);
    expect(f.damage, isEmpty);
    expect(parseMonsterAttack('The ape makes two Fist attacks.'), isNull);
    expect(parseMonsterAttack('Tiro per colpire a distanza: −1, gittata 9/36 m. Colpito: 1 danni perforanti.')!.bonus, -1);
  });
}
