// REG057 — CD del tiro salvezza: lib/rules/incantesimi/reg057_cd_tiro_salvezza.dart.
// Esempio della regola: Carisma +4, competenza +3 → CD 15 (SRD 5.2.1 p. 106).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG057: 8 + mod. della caratteristica + competenza', () {
    expect(saveDc(abilityMod: 4, proficiency: 3), 15);
    expect(saveDc(abilityMod: 0, proficiency: 2), 10);
    expect(saveDc(abilityMod: 5, proficiency: 6), 19);
  });
}
