// REG038 — Prova con uno strumento: lib/rules/equipaggiamento/reg038_prova_strumento.dart.
// Esempio della regola: Destrezza +3, competente, livello 1 → +5; con l'abilità → vantaggio.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG038: competenza nello strumento e vantaggio con l\'abilità', () {
    final c = toolCheck(abilityMod: 3, toolProficient: true, proficiency: 2);
    expect(c.bonus.value, 5);
    expect(c.advantage, isFalse);
    final both = toolCheck(abilityMod: 3, toolProficient: true, proficiency: 2, skillProficient: true);
    expect(both.bonus.value, 5);
    expect(both.mode, RollMode.advantage);
    // Senza competenza nello strumento: solo il modificatore, niente vantaggio.
    final none = toolCheck(abilityMod: 3, toolProficient: false, proficiency: 2, skillProficient: true);
    expect(none.bonus.value, 3);
    expect(none.advantage, isFalse);
  });
}
