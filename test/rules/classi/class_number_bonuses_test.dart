// REG066 — privilegi che cambiano un numero: ogni codice esiste nei dati delle classi e ha i valori
// del testo SRD 5.2.1.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';
import '../fondamenta_helpers.dart';
import 'classi_helpers.dart';

void main() {
  test('ogni codice è un privilegio di una classe o sottoclasse SRD, al livello giusto', () {
    final levels = <String, int>{};
    for (final e in classEntries()) {
      for (final f in klass(e.id).features) {
        levels.putIfAbsent(f.code, () => f.level);
      }
    }
    for (final e in packEntries('classes_srd.json', 'subclass')) {
      for (final f in SubclassData.fromData(e.data)!.features) {
        levels.putIfAbsent(f.code, () => f.level);
      }
    }
    expect({for (final code in featureBonuses.keys) code: levels[code]}, {
      'fastMovement': 5, 'roving': 6, 'unarmoredMovement': 2, 'draconicResilience': 3, 'jackOfAllTrades': 2,
      'auraOfProtection': 6, 'disciplinedSurvivor': 14, 'slipperyMind': 15, 'primalChampion': 20, 'bodyAndMind': 20,
    });
  });

  test('valori del testo', () {
    for (final code in ['fastMovement', 'roving']) {
      expect((featureBonuses[code]!.speed, featureBonuses[code]!.speedLimit), (10, SpeedLimit.heavyArmor));
    }
    expect(klass('CLS008').column(featureBonuses['unarmoredMovement']!.speedColumn!), isNotNull);
    for (final code in ['primalChampion', 'bodyAndMind']) {
      expect(featureBonuses[code]!.abilities.values, [4, 4]);
      expect(featureBonuses[code]!.abilityMax, 25);
    }
    expect(featureBonuses['disciplinedSurvivor']!.saves, Ast.values.toSet());
  });
}
