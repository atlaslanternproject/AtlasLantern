// REG148 — Arti marziali (SRD 5.2.1 p. 50) sui dati veri del Monaco e delle armi.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';
import '../fondamenta_helpers.dart';
import 'classi_helpers.dart';

void main() {
  final weapons = {for (final e in packEntries('weapons_srd.json', 'weapon')) e.id: e.data};

  test('dado per livello, dalla colonna della classe; nessun\'altra classe ce l\'ha', () {
    final monk = klass('CLS008');
    expect([for (final l in [1, 4, 5, 10, 11, 16, 17, 20]) martialArtsDie(monk, l)],
        ['1d6', '1d6', '1d8', '1d8', '1d10', '1d10', '1d12', '1d12']);
    expect([for (final e in classEntries()) if (martialArtsDie(klass(e.id), 1) != null) e.id], ['CLS008']);
    expect(martialArtsDie(monk, 0), isNull);
    expect(martialArtsDie(monk, 21), isNull);
  });

  test('armi da monaco: semplici da mischia e da guerra leggere da mischia', () {
    final monk = {for (final e in weapons.entries) if (isMonkWeapon(e.value)) e.key};
    expect(monk, {for (var i = 1; i <= 10; i++) 'WPN${'$i'.padLeft(3, '0')}', 'WPN026', 'WPN027'});
  });

  test('valgono solo senza armatura, senza scudo e con sole armi da monaco', () {
    final club = weapons['WPN010']!, sword = weapons['WPN028']!;
    expect(martialArtsActive(wielded: const [], armor: false, shield: false), isTrue);
    expect(martialArtsActive(wielded: [club], armor: false, shield: false), isTrue);
    expect(martialArtsActive(wielded: [club, sword], armor: false, shield: false), isFalse);
    expect(martialArtsActive(wielded: [club], armor: true, shield: false), isFalse);
    expect(martialArtsActive(wielded: const [], armor: false, shield: true), isFalse);
  });

  test('colpo senz\'armi: +5, 1d6 + 3, CD 13, azione bonus, passaggi spiegati', () {
    final a = martialUnarmed(die: '1d6', strMod: 1, dexMod: 3, proficiency: 2);
    expect((a.ability, a.hit.value, a.damage.dice, a.damage.modifier.value, a.saveDc.value, a.bonusAction), (Ast.dex, 5, '1d6', 3, 13, true));
    expect([for (final s in a.saveDc.steps) (s.code, s.value)], [('base', 8), ('mod.ability', 3), ('prof', 2)]);
    expect(a.hit.steps.first.detail, 'dex');
  });

  test('Forza più alta: si propone la Forza', () {
    final a = martialUnarmed(die: '1d8', strMod: 4, dexMod: 2, proficiency: 3);
    expect((a.ability, a.hit.value, a.damage.modifier.value, a.saveDc.value), (Ast.str, 7, 4, 15));
  });

  test('arma da monaco: il dado più alto; attacco in più senza modificatore; senza competenza', () {
    MartialAttack w(String dice, {String die = '1d6', bool proficient = true, bool extra = false}) =>
        martialWeapon(die: die, dice: dice, strMod: 1, dexMod: 3, proficiency: 2, proficient: proficient, extraAttack: extra);
    expect(w('1d4').damage.dice, '1d6');
    expect(w('1d8').damage.dice, '1d8');
    expect(w('1d8', die: '1d10').damage.dice, '1d10');
    expect(w('1d4', extra: true).damage.modifier.value, 0);
    expect(w('1d4', proficient: false).hit.value, 3);
    expect(bestMartialDie('2d6', '1d12'), '2d6');
    expect(bestMartialDie('1', '1d6'), '1d6');
  });
}
