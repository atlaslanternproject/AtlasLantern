// REG066: privilegi e colonne della classe a un livello (24/12/2026), dati veri SRD 5.2.1.
// Se fallisce: lib/rules/classi/reg066_privilegi_livello.dart o i dati delle classi.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';
import 'classi_helpers.dart';

void main() {
  test('Barbaro: Ire, Danni dell\'ira e Padronanza d\'armi in tutti i 20 livelli', () {
    final c = klass('CLS001');
    const rages = [2, 2, 3, 3, 3, 4, 4, 4, 4, 4, 4, 5, 5, 5, 5, 5, 6, 6, 6, 6];
    const mastery = [2, 2, 2, 3, 3, 3, 3, 3, 3, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4];
    for (var l = 1; l <= 20; l++) {
      expect(classColumnAt(c, 'rages', l), rages[l - 1], reason: 'livello $l');
      expect(classColumnAt(c, 'rageDamage', l), l < 9 ? '+2' : l < 16 ? '+3' : '+4', reason: 'livello $l');
      expect(classColumnAt(c, 'weaponMastery', l), mastery[l - 1], reason: 'livello $l');
    }
    expect(classFeaturesAt(c, 1).map((f) => f.name['en']), ['Rage', 'Unarmored Defense', 'Weapon Mastery']);
    expect(classFeaturesAt(c, 1).first.name['it'], 'Ira');
    expect(classFeaturesAt(c, 20).single.name['en'], 'Primal Champion');
  });

  test('Bardo, Chierico, Druido: Dado bardico, Incanalare divinità, Forma selvatica', () {
    expect([for (var l = 1; l <= 20; l++) classColumnAt(klass('CLS002'), 'bardicDie', l)],
        [...List.filled(4, 'D6'), ...List.filled(5, 'D8'), ...List.filled(5, 'D10'), ...List.filled(6, 'D12')]);
    expect([for (var l = 1; l <= 20; l++) classColumnAt(klass('CLS003'), 'channelDivinity', l)],
        [null, ...List.filled(4, 2), ...List.filled(12, 3), ...List.filled(3, 4)]);
    expect([for (var l = 1; l <= 20; l++) classColumnAt(klass('CLS004'), 'wildShape', l)],
        [null, ...List.filled(4, 2), ...List.filled(11, 3), ...List.filled(4, 4)]);
  });

  test('privilegi fino a un livello: in ordine, senza quelli dei livelli dopo', () {
    final upTo5 = classFeaturesUpTo(klass('CLS002'), 5);
    expect(upTo5.every((f) => f.level <= 5), isTrue);
    expect(upTo5.last.code, 'fontOfInspiration');
    expect(() => classFeaturesAt(klass('CLS002'), 21), throwsRangeError);
  });
}
