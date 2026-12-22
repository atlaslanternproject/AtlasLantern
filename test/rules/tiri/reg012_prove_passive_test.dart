// REG012 — Prove passive (Percezione passiva in evidenza): lib/rules/tiri/reg012_prove_passive.dart.
// Esempio della regola: Saggezza 15, competente in Percezione, livello 1 → 10 + 2 + 2 = 14.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG012: Prove passive (Percezione passiva in evidenza)', () {
    final scores = {Ast.wis: 15, Ast.dex: 12};
    expect(passiveCheck(Abl.perception, scores: scores, proficient: {Abl.perception}, level: 1).value, 14);
    expect(passiveCheck(Abl.perception, scores: scores, proficient: const {}, level: 1, mode: RollMode.advantage).value, 17);
    expect(passiveCheck(Abl.stealth, scores: scores, proficient: const {}, level: 1, mode: RollMode.disadvantage).value, 6);
    expect(passivePerception(wisMod: 2, proficient: true, proficiency: 2).value, 14);
  });
}
