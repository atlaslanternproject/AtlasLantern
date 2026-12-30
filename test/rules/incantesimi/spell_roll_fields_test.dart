// Campi facoltativi dei tiri (30/12/2026): niente critico (noCrit), niente metà (noSave),
// tiro a parte fuori dal totale (apart), nome proprio (label), frase (note). Dadi fissi.
// Voci pubbliche dal pacchetto SRD; le due private con voci finte della stessa forma.
// Se fallisce: lib/rules/incantesimi/spell_roll.dart e spell_action.dart.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';
import '../fondamenta_helpers.dart';

void main() {
  final bySpell = {
    for (final e in packEntries('spell_actions_srd.json', spellActionType))
      e.data['spell']! as String: SpellAction.fromData(e.data)!,
  };
  SpellAction a(String id) => bySpell[id]!;
  int Function(int) fixed(int v) => (_) => v;
  const dmg = {SpellRollKind.damage};
  SpellRollResult roll(SpellAction s, int level, {Set<int> crit = const {}}) =>
      rollSpell(s, planSpellRoll(s, level), kinds: dmg, die: fixed(2), critical: crit);

  test('Controllare acqua: metà se il tiro salvezza riesce', () {
    final r = roll(a('SPL186'), 4);
    expect([r.total, r.onSuccessfulSave], [4, 2]);
  });

  test('Coltello di ghiaccio: il critico raddoppia solo 1d10; esplosione a parte con il tiro salvezza', () {
    final s = a('SPL013');
    expect(s.save?.code, 'AST002');
    final r = roll(s, 1, crit: {0});
    expect([r.main.single.values.length, r.main.single.total], [2, 4]);
    expect([r.apart.single.values.length, r.apart.single.total, r.apart.single.spec.note], [2, 4, 'explosion']);
    expect(r.total, 4, reason: 'l\'esplosione non entra nel totale');
    expect(r.onSuccessfulSave, isNull, reason: 'il tiro salvezza non riguarda il colpo');
    expect(r.savesHalf(r.apart.single), isFalse, reason: 'se riesce: nessun danno');
    expect(roll(s, 3).apart.single.values.length, 4, reason: 'slot 3: 4d6');
  });

  test('Sfera al vetriolo: metà solo per i 10d4; i 5d4 a parte, solo con tiro salvezza fallito', () {
    final r = roll(a('SPL216'), 4);
    expect([r.total, r.onSuccessfulSave], [20, 10]);
    expect([r.apart.single.total, r.apart.single.spec.noSave, r.apart.single.spec.note], [10, true, 'next_turn_failed_save']);
  });

  test('Resistenza e Banchetto degli eroi: etichette proprie', () {
    expect(a('CAN024').rolls.single.label, 'damage_taken');
    expect(a('SPL271').rolls.single.label, 'max_hp');
    final r = rollSpell(a('CAN024'), planSpellRoll(a('CAN024'), 1), kinds: {SpellRollKind.penalty}, die: fixed(3));
    expect(r.totals, {'damage_taken': 3});
  });

  test('voce finta come la privata a due turni: due righe, niente somma, tiro salvezza solo sul secondo', () {
    final s = SpellAction.fromData({
      'spell': 'SPL900', 'batch': 1, 'save': 'AST002', 'onSave': 'none',
      'rolls': [
        {'dice': '2d6', 'kind': 'damage', 'damage': 'DMG003', 'noSave': true, 'apart': true, 'note': 'start_of_turn'},
        {'dice': '2d6', 'kind': 'damage', 'damage': 'DMG001', 'apart': true, 'note': 'end_of_turn'},
      ],
    })!;
    final r = roll(s, 3);
    expect([r.main, r.total, r.onSuccessfulSave], [isEmpty, 0, null]);
    expect([for (final p in r.apart) p.total], [4, 4]);
  });

  test('voce finta come la privata colpo + area: metà del tiro salvezza solo sul secondo tiro', () {
    final s = SpellAction.fromData({
      'spell': 'SPL901', 'batch': 1, 'save': 'AST002', 'onSave': 'half',
      'rolls': [
        {'dice': '4d8', 'kind': 'damage', 'damage': 'DMG006', 'onHit': true, 'noSave': true, 'note': 'half_on_miss'},
        {'dice': '2d8', 'kind': 'damage', 'damage': 'DMG006', 'noCrit': true, 'apart': true, 'note': 'nearby_creatures'},
      ],
    })!;
    final r = roll(s, 3, crit: {0});
    expect([r.total, r.onSuccessfulSave], [16, null], reason: 'critico: 8d8 sul colpo; la metà non lo riguarda');
    expect([r.apart.single.values.length, r.savesHalf(r.apart.single), r.apart.single.total ~/ 2], [2, true, 2]);
  });

  test('campi sbagliati: il controllo dei pacchetti li segnala', () {
    final p = spellActionProblems({
      'spell': 'SPL900', 'batch': 1,
      'rolls': [{'dice': '1d6', 'kind': 'heal', 'noSave': true, 'note': 'boh', 'label': 'boh', 'apart': 1}],
    });
    expect(p, containsAll(['noSave senza tiro salvezza', 'note sconosciuta', 'label sconosciuta', 'apart vale solo true']));
  });
}
