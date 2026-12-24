// REG051 — Prerequisiti di un talento: lib/rules/origini/reg051_prerequisiti_talento.dart.
// Esempio della regola: Lottatore (4º livello, Forza o Destrezza 13).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';
import 'origini_helpers.dart';

void main() {
  const scores = {Ast.str: 12, Ast.dex: 14};
  test('REG051: Lottatore, livello e Forza o Destrezza 13', () {
    final p = FeatPrerequisite.fromData(feat('TLN052').data['prerequisite']);
    expect(p.level, 4);
    expect(missingFeatPrerequisites(p, level: 4, scores: scores), isEmpty);
    expect(missingFeatPrerequisites(p, level: 3, scores: scores), ['level']);
    expect(missingFeatPrerequisites(p, level: 4, scores: {Ast.str: 12, Ast.dex: 12}), ['ability']);
  });

  test('REG051: privilegi (stile di combattimento, incantesimi) e nessun prerequisito', () {
    final archery = FeatPrerequisite.fromData(feat('TLN075').data['prerequisite']);
    expect(missingFeatPrerequisites(archery, level: 1, scores: scores), ['feature']);
    expect(missingFeatPrerequisites(archery, level: 1, scores: scores, features: {'fightingStyle'}), isEmpty);
    final recall = FeatPrerequisite.fromData(feat('TLN031').data['prerequisite']);
    expect(missingFeatPrerequisites(recall, level: 18, scores: scores), ['level', 'feature']);
    final alert = FeatPrerequisite.fromData(feat('TLN005').data['prerequisite']);
    expect(missingFeatPrerequisites(alert, level: 1, scores: const {}), isEmpty);
  });
}
