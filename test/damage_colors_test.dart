// Colori dei tipi di danno (F1): contrasto ≥ 4,5 (vale anche come testo colorato) sulle
// card di tutti gli stili, scuro e chiaro, in tutte le tavolozze per il daltonismo e con
// l'alto contrasto; ΔE ≥ 11 tra ogni coppia in visione normale.
// Se fallisce: core/theme/atlas_damage_colors.dart.
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/core/theme/atlas_damage_colors.dart';
import 'package:atlaslantern_flutter/core/theme/atlas_palette.dart';
import 'package:atlaslantern_flutter/core/theme/atlas_palette_adapt.dart';
import 'package:atlaslantern_flutter/core/theme/atlas_selection.dart';
import 'package:atlaslantern_flutter/core/theme/atlas_style.dart';
import 'package:flutter_test/flutter_test.dart';
import 'color_vision_delta_test.dart' show labOf, deltaE2000;

const _normal = [1.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 1.0];

void main() {
  for (final light in [false, true]) {
    final theme = light ? 'chiaro' : 'scuro';
    test('$theme: contrasto ≥ 4,5 su ogni card, stile e tavolozza', () {
      for (final s in atlasStyles) {
        for (final vision in colorVisionModes) {
          for (final hc in [false, true]) {
            final p = buildAppTheme(style: s.id, light: light, colorVision: vision, highContrast: hc)
                .extension<AtlasPalette>()!;
            for (final code in damageColorCodes) {
              for (final g in cardGrounds(p)) {
                final c = contrastRatio(damageColor(code, light: light)!, g);
                expect(c, greaterThanOrEqualTo(4.5), reason: '${s.id} $vision hc=$hc $code: $c');
              }
            }
          }
        }
      }
    });
    test('$theme: 13 colori distinti (ΔE ≥ 11)', () {
      final codes = damageColorCodes;
      for (var i = 0; i < codes.length; i++) {
        for (var j = i + 1; j < codes.length; j++) {
          final d = deltaE2000(labOf(damageColor(codes[i], light: light)!, _normal),
              labOf(damageColor(codes[j], light: light)!, _normal));
          expect(d, greaterThanOrEqualTo(11), reason: '${codes[i]}-${codes[j]}: $d');
        }
      }
    });
  }
}
