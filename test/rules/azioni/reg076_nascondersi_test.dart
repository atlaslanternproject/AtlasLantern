// REG076 — Nascondersi: CD 15, il totale diventa la CD per trovarti (SRD 5.2.1 p. 183).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('esempi', () {
    expect(hideResult(17), (hidden: true, findDc: 17));
    expect(hideResult(15), (hidden: true, findDc: 15));
    expect(hideResult(14), (hidden: false, findDc: null));
    expect(findsHidden(17, 17), isTrue);
    expect(findsHidden(16, 17), isFalse);
  });
}
