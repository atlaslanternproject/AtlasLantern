// REG042 — Gittata: lib/rules/equipaggiamento/reg042_gittata.dart.
// Esempio della regola: Arco corto 80/320 → 60 normale, 100 svantaggio, 400 fuori portata.
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REG042: normale, lunga (svantaggio), oltre la lunga', () {
    RangeBand at(int d) => rangeBand(distanceFt: d, normalFt: 80, longFt: 320);
    expect(at(60), RangeBand.normal);
    expect(at(80), RangeBand.normal);
    expect(at(100), RangeBand.long);
    expect(at(320), RangeBand.long);
    expect(at(400), RangeBand.outOfRange);
  });
}
