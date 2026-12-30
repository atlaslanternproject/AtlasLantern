// REG147 — Prerequisiti delle Suppliche occulte (SRD 5.2.1 p. 71) sui dati veri del Warlock.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';
import 'classi_helpers.dart';

void main() {
  final options = klass('CLS012').choices.first.options;
  ClassOption o(String c) => options.firstWhere((x) => x.code == c);

  test('al 1° livello solo le cinque senza prerequisito', () {
    expect({for (final x in options) if (optionAllowed(x, 1)) x.code},
        {'armorOfShadows', 'eldritchMind', 'pactOfTheBlade', 'pactOfTheChain', 'pactOfTheTome'});
  });

  test('livello, supplica già presa, trucchetto che fa danni', () {
    expect(optionAllowed(o('thirstingBlade'), 5), isFalse);
    expect(optionAllowed(o('thirstingBlade'), 5, taken: {'pactOfTheBlade'}), isTrue);
    expect(optionAllowed(o('agonizingBlast'), 2), isFalse);
    expect(optionAllowed(o('agonizingBlast'), 2, cantripKinds: {'damage'}), isTrue);
  });
}
