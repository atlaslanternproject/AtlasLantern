// REG039 — Caratteristica dell'attacco: lib/rules/equipaggiamento/reg039_caratteristica_arma.dart.
// Esempio della regola: Pugnale (accurata), FOR +1 e DES +3 → Destrezza consigliata.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG039: mischia Forza, distanza Destrezza, accurata a scelta (prima la più alta)', () {
    expect(weaponAbilities(melee: true, finesse: false, strMod: 1, dexMod: 3), [Ast.str]);
    expect(weaponAbilities(melee: false, finesse: false, strMod: 3, dexMod: 1), [Ast.dex]);
    expect(weaponAbilities(melee: true, finesse: true, strMod: 1, dexMod: 3), [Ast.dex, Ast.str]);
    expect(weaponAbilities(melee: true, finesse: true, strMod: 2, dexMod: 2), [Ast.str, Ast.dex]);
  });
}
