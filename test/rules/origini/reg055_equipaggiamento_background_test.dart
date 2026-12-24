// REG055 — Equipaggiamento del background: lib/rules/origini/reg055_equipaggiamento_background.dart.
// Esempio della regola: Soldato con i dadi (A) o 50 mo (B).
import 'package:atlaslantern_flutter/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';
import 'origini_helpers.dart';

void main() {
  test('REG055: Soldato, A con lo stesso gioco scelto come strumento; B = 50 mo', () {
    final d = background('BCK015').data;
    expect(backgroundTool(d), isNull); // va scelto
    expect(backgroundTool(d, pick: 'TLS021'), 'TLS021');
    expect(backgroundTool(d, pick: 'OBJ001'), isNull);
    final a = backgroundEquipment(d, 'a', toolPick: 'TLS021')!;
    expect(a.items, [('WPN005', 1), ('WPN011', 1), ('OBJ058', 20), ('TLS021', 1), ('OBJ012', 1), ('OBJ036', 1), ('OBJ001', 1)]);
    expect(a.gp, 14);
    expect(backgroundEquipment(d, 'a'), isNull); // manca il gioco
    final b = backgroundEquipment(d, 'b')!;
    expect([b.items, b.gp], [<(String, int)>[], 50]);
  });

  test('REG055: Accolito con il simbolo sacro a scelta; Criminale tutto fisso', () {
    final acolyte = background('BCK001').data;
    expect(backgroundTool(acolyte), 'TLS003');
    expect(backgroundEquipment(acolyte, 'a'), isNull);
    expect(backgroundEquipment(acolyte, 'a', picks: ['OBJ001']), isNull); // non è un simbolo sacro
    final a = backgroundEquipment(acolyte, 'a', picks: ['OBJ083'])!;
    expect(a.items, [('TLS003', 1), ('OBJ055', 1), ('OBJ083', 1), ('OBJ070', 10), ('OBJ092', 1)]);
    expect(a.gp, 8);
    final crim = backgroundEquipment(background('BCK005').data, 'a')!;
    expect(crim.items.first, ('WPN008', 2));
    expect(crim.gp, 16);
  });
}
