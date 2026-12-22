// Colori delle scuole (Q11-3): 8 colori distinguibili anche con il daltonismo (ΔE ≥ 8
// tra ogni coppia simulando visione normale, protanopia, deuteranopia, tritanopia) e
// con contrasto ≥ 3 (grafica) sulle card di tutti gli stili, scuro e chiaro.
// Se fallisce: core/theme/atlas_school_colors.dart.
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/core/theme/atlas_palette.dart';
import 'package:atlaslantern_flutter/core/theme/atlas_school_colors.dart';
import 'package:atlaslantern_flutter/core/theme/atlas_selection.dart';
import 'package:atlaslantern_flutter/core/theme/atlas_style.dart';
import 'package:flutter_test/flutter_test.dart';
import 'color_vision_delta_test.dart' show labOf, deltaE2000, protanM, tritanM;

const _normal = [1.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 1.0];
const _deutan = [0.367322, 0.860646, -0.227968, 0.280085, 0.672501, 0.047413, -0.011820, 0.042940, 0.968881];

void main() {
  for (final light in [false, true]) {
    final theme = light ? 'chiaro' : 'scuro';
    test('$theme: 8 scuole distinguibili in 4 visioni (ΔE ≥ 8)', () {
      for (final (vision, m) in [
        ('normale', _normal),
        ('protan', protanM),
        ('deutan', _deutan),
        ('tritan', tritanM),
      ]) {
        for (var i = 0; i < spellSchools.length; i++) {
          for (var j = i + 1; j < spellSchools.length; j++) {
            final a = schoolColor(spellSchools[i], light: light)!,
                b = schoolColor(spellSchools[j], light: light)!;
            final d = deltaE2000(labOf(a, m), labOf(b, m));
            expect(d, greaterThanOrEqualTo(8), reason: '$vision ${spellSchools[i]}-${spellSchools[j]}: $d');
          }
        }
      }
    });
    test('$theme: cornici a contrasto ≥ 3 sulle card di ogni stile', () {
      for (final s in atlasStyles) {
        final p = buildAppTheme(style: s.id, light: light).extension<AtlasPalette>()!;
        for (final school in spellSchools) {
          for (final g in cardGrounds(p)) {
            final c = contrastRatio(schoolColor(school, light: light)!, g);
            expect(c, greaterThanOrEqualTo(3), reason: '${s.id} $school: $c');
          }
        }
      }
    });
  }
}
