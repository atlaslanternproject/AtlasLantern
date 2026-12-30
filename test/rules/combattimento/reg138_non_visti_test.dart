// REG138 — Attaccanti e bersagli non visti (SRD 5.2.1).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('chi vede chi', () {
    expect(unseenRollMode(youSeeTarget: false, targetSeesYou: true), RollMode.disadvantage);
    expect(unseenRollMode(youSeeTarget: true, targetSeesYou: false), RollMode.advantage);
    expect(unseenRollMode(youSeeTarget: false, targetSeesYou: false), RollMode.normal);
  });
}
