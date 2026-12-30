// REG085 — Attacchi di opportunità (SRD 5.2.1 p. 15).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('chi provoca e chi no', () {
    expect(provokesOpportunityAttack(leavesReach: true, mode: LeaveMode.ownMovement), isTrue);
    expect(provokesOpportunityAttack(leavesReach: true, mode: LeaveMode.ownMovement, disengaged: true), isFalse);
    expect(provokesOpportunityAttack(leavesReach: true, mode: LeaveMode.teleport), isFalse);
    expect(provokesOpportunityAttack(leavesReach: true, mode: LeaveMode.forcedMovement), isFalse);
    expect(provokesOpportunityAttack(leavesReach: true, mode: LeaveMode.ownMovement, seen: false), isFalse);
    expect(provokesOpportunityAttack(leavesReach: false, mode: LeaveMode.ownMovement), isFalse);
  });
}
