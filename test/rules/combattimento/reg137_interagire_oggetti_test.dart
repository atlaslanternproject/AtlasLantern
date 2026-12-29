// REG137 — Interagire con gli oggetti (SRD 5.2.1).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('una gratis', () {
    expect(interactionNeedsUtilize(0), isFalse);
    expect(interactionNeedsUtilize(1), isTrue);
  });
}
