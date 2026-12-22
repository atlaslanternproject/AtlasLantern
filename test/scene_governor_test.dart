// Regolatore delle scene (08/12/2026): se i fotogrammi sono lenti la scena si
// ridisegna meno spesso (fino a 1/4), poi torna a 30 al secondo quando va bene.
import 'package:atlaslantern_flutter/core/widgets/layout/style_scenes/scene_governor.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('rallenta quando fatica e torna fluida', () {
    final g = SceneGovernor.instance..gapMs = sceneBaseGapMs;
    g.adjust(20);
    expect(g.gapMs, 66);
    g..adjust(30)..adjust(30)..adjust(30);
    expect(g.gapMs, 132); // mai oltre 1/4
    g.adjust(10);
    expect(g.gapMs, 132); // zona di mezzo: resta
    g..adjust(4)..adjust(4)..adjust(4);
    expect(g.gapMs, sceneBaseGapMs);
  });
}
