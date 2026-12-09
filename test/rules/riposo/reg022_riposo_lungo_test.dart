// REG022 — Riposo lungo: lib/rules/riposo/reg022_riposo_lungo.dart.
// Esempio della regola: finito alle 8:00 → il prossimo si può iniziare dalle 24:00.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG022: Riposo lungo', () {
    final end = DateTime(2026, 12, 9, 8);
    expect(canStartLongRest(end, DateTime(2026, 12, 9, 23)), isFalse);
    expect(canStartLongRest(end, DateTime(2026, 12, 10, 0)), isTrue);
    final l = const RestState(hp: HitPoints(current: 1, max: 20, temp: 4), hitDiceLeft: 0, hitDiceMax: 3, exhaustion: 2).longRest();
    expect([l.hp.current, l.hp.temp, l.hitDiceLeft, l.exhaustion], [20, 0, 3, 1]);
  });
}
