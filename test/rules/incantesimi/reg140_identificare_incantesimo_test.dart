// REG140 — Identificare un incantesimo in corso (SRD 5.2.1).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('CD 15', () {
    expect(canTryIdentify(instantaneous: true, ongoing: true), isFalse);
    expect(identifiesSpell(15), isTrue);
    expect(identifiesSpell(14), isFalse);
  });
}
