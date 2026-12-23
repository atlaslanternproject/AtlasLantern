// REG049 — Armatura senza addestramento: lib/rules/equipaggiamento/reg049_addestramento_armature.dart.
// Esempio della regola: Cotta di maglia senza addestramento → svantaggio FOR/DES, niente incantesimi.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG049: svantaggio a Forza e Destrezza e niente incantesimi', () {
    final u = untrainedArmor(wearingArmor: true, trained: false);
    expect(u.disadvantageOn, {Ast.str, Ast.dex});
    expect(u.canCastSpells, isFalse);
    expect(untrainedArmor(wearingArmor: true, trained: true).canCastSpells, isTrue);
    expect(untrainedArmor(wearingArmor: false, trained: false).disadvantageOn, isEmpty);
  });
}
