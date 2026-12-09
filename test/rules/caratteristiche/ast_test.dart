// AST001–AST006 (lib/rules/caratteristiche/ast.dart): codici = voci del compendio, nomi e
// sigle nelle traduzioni uguali ai dati (una sola verità).
import 'package:atlaslantern_flutter/rules/caratteristiche/ast.dart';
import 'package:flutter_test/flutter_test.dart';
import '../fondamenta_helpers.dart';

void main() {
  final entries = packEntries('rules_srd.json', 'ability');

  test('sei caratteristiche, codici uguali alle voci', () {
    expect([for (final a in Ast.values) a.code], [for (final e in entries) e.id]);
    expect([for (final e in entries) e.data['code']], [for (final a in Ast.values) a.name]);
    expect(Ast.byCode('AST002'), Ast.dex);
    expect(Ast.byCode('AST999'), isNull);
  });

  test('nomi IT/EN delle traduzioni = nomi delle voci; sigle FOR/STR', () async {
    for (final lang in ['it', 'en']) {
      final l = await l10nFor(lang);
      for (final e in entries) {
        expect(l.ruleAbilityName(e.id), e.name[lang], reason: '${e.id} $lang');
        expect(e.aliases[lang], [l.ruleAbilityAbbr(e.id)], reason: '${e.id} $lang');
      }
    }
    expect((await l10nFor('it')).ruleAbilityAbbr(Ast.str.code), 'FOR');
    expect((await l10nFor('en')).ruleAbilityAbbr(Ast.str.code), 'STR');
  });
}
