// Guida della Mappa (prove del 09/12/2026): ogni passo illumina ciò di cui parla e il
// fumetto non lo copre. Qui i calcoli puri: striscia libera nella colonna del fumetto,
// barra laterale ignorata, Lucien trasparente solo se coprirebbe un elemento illuminato.
// Se fallisce: guide/guide_layout.dart o guide/guide_steps.dart.
import 'dart:ui';
import 'package:atlaslantern_flutter/features/mascot/presentation/guide/guide_layout.dart';
import 'package:atlaslantern_flutter/features/mascot/presentation/guide/guide_steps.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('passi 2 e 3: illuminano proprio i luoghi di cui parlano', () {
    expect(startGuideSteps[1].targets, [
      GuideTargets.place('tavern'), GuideTargets.place('table'),
      GuideTargets.nav(1), GuideTargets.nav(2),
    ]);
    expect(startGuideSteps[2].targets, [GuideTargets.nav(3), GuideTargets.nav(4), GuideTargets.homeContinue]);
  });

  test('computer: la barra laterale non toglie spazio al fumetto', () {
    // 1280 × 800: voci della barra a sinistra, Tavolo e Taverna nella metà bassa.
    const holes = [
      Rect.fromLTWH(0, 130, 200, 60),
      Rect.fromLTWH(0, 190, 200, 60),
      Rect.fromLTWH(790, 400, 145, 190),
      Rect.fromLTWH(667, 552, 145, 190),
    ];
    expect(bubbleZone(holes, 800), isNull, reason: 'contando la barra non c\'è posto');
    final column = bubbleColumn(1280, 800, 600);
    final zone = bubbleZone(holes, 800, column: column)!;
    expect(zone.top, 0);
    expect(zone.bottom, lessThanOrEqualTo(400));
    for (final h in holes.where((h) => h.overlaps(column))) {
      expect(h.top, greaterThanOrEqualTo(zone.bottom));
    }
  });

  test('Lucien resta in basso a sinistra; trasparente solo se copre un elemento', () {
    final column = bubbleColumn(390, 844, 600);
    final lucien = lucienRect(column, 140, 16);
    expect(lucien, const Rect.fromLTWH(16, 688, 140, 140));
    expect(lucien.overlaps(const Rect.fromLTWH(70, 760, 90, 84)), isTrue, reason: 'voce Taverna');
    expect(lucien.overlaps(const Rect.fromLTWH(220, 760, 90, 84)), isFalse, reason: 'voce Biblioteca');
  });
}
