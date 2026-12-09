// REG014 — Condizioni sui tiri d20: lib/rules/condizioni/reg014_condizioni_tiri_d20.dart.
// Esempio della regola: Avvelenato → svantaggio agli attacchi e alle prove; Paralizzato → fallisce i TS di Forza e Destrezza.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG014: Condizioni sui tiri d20', () {
    final p = d20Effect({'disadvantage.attack', 'disadvantage.check'}, D20TestKind.attack);
    expect(p.disadvantage, 1);
    expect(d20Effect({'fail.save.str'}, D20TestKind.save, ability: Ast.str).autoFail, isTrue);
    expect(attackedEffect({'crit.within5ft'}, within5ft: true).autoCritOnHit, isTrue);
  });
}
