// Punteggi finali (30/12/2026, character_scores.dart): serie più aumenti di background e talenti,
// poi le correzioni del DM. Un personaggio senza costruzione ha gli stessi numeri di prima.
import 'package:atlaslantern_flutter/features/characters/domain/character.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_scores.dart';
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

const _array = {Ast.str: 15, Ast.dex: 14, Ast.con: 13, Ast.int_: 12, Ast.wis: 10, Ast.cha: 8};
CharacterBase _base(CharacterBuild b, {Map<Ast, int> scores = _array}) => CharacterBase(name: 'x', abilities: scores, build: b);

void main() {
  test('senza costruzione: i punteggi salvati, uguali a prima', () {
    final b = CharacterBase(name: 'x', strength: 17);
    expect(finalStrength(b), 17);
    expect(finalAbilities(_base(const CharacterBuild())), _array);
  });

  test('background e talenti si sommano, mai oltre 20', () {
    const build = CharacterBuild(
      background: BackgroundPick('BCK015', increase: {'AST001': 2, 'AST003': 1}),
      feats: [FeatPick('TLN009', source: FeatSource.classFeature, level: 4, choices: {'abilities': ['AST001', 'AST001']})],
    );
    expect(finalStrength(_base(build)), 19);
    expect(finalAbilities(_base(build))[Ast.con], 14);
    expect(finalStrength(_base(build, scores: {..._array, Ast.str: 18})), 20);
    expect(finalStrength(_base(build, scores: {..._array, Ast.str: 24})), 24, reason: 'un punteggio già oltre 20 non si abbassa');
  });

  test('la correzione a mano vince su tutto', () {
    final build = CharacterBuild(
      background: const BackgroundPick('BCK015', increase: {'AST001': 2, 'AST003': 1}),
      overrides: [BaseOverride(abilityOverridePath(Ast.str), 9, base: 17)],
    );
    expect(finalStrength(_base(build)), 9);
  });
}
