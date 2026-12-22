// Colori degli oggetti (F4): contrasto ≥ 7 (AAA) sulle card di tutti gli stili, scuro e
// chiaro, in tutte le tavolozze per il daltonismo e con l'alto contrasto; ΔE ≥ 10 tra ogni
// coppia della stessa serie (categorie, rarità) in 4 visioni.
// Se fallisce: core/theme/atlas_item_colors.dart.
import 'package:atlaslantern_flutter/compendium/domain/item_price.dart';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/core/theme/atlas_item_colors.dart';
import 'package:atlaslantern_flutter/core/theme/atlas_palette.dart';
import 'package:atlaslantern_flutter/core/theme/atlas_palette_adapt.dart';
import 'package:atlaslantern_flutter/core/theme/atlas_selection.dart';
import 'package:atlaslantern_flutter/core/theme/atlas_style.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'color_vision_delta_test.dart' show labOf, deltaE2000, protanM, tritanM;

const _normal = [1.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 1.0];
const _deutan = [0.367322, 0.860646, -0.227968, 0.280085, 0.672501, 0.047413, -0.011820, 0.042940, 0.968881];

void main() {
  test('stesse chiavi e stesso ordine dei codici del compendio', () {
    expect(itemCategories, itemCategoryCodes);
    expect(itemRarities, itemRarityCodes);
  });
  for (final light in [false, true]) {
    final theme = light ? 'chiaro' : 'scuro';
    final series = {
      'categorie': {for (final c in itemCategories) c: itemCategoryColor(c, light: light)!},
      'rarità': {for (final r in itemRarities) r: itemRarityColor(r, light: light)!},
    };
    test('$theme: contrasto AAA (≥ 7) su ogni card, stile e tavolozza', () {
      for (final s in atlasStyles) {
        for (final vision in colorVisionModes) {
          for (final hc in [false, true]) {
            final p = buildAppTheme(style: s.id, light: light, colorVision: vision, highContrast: hc)
                .extension<AtlasPalette>()!;
            for (final set in series.values) {
              for (final MapEntry(:key, :value) in set.entries) {
                for (final g in cardGrounds(p)) {
                  final c = contrastRatio(value, g);
                  expect(c, greaterThanOrEqualTo(7), reason: '${s.id} $vision hc=$hc $key: $c');
                }
              }
            }
          }
        }
      }
    });
    for (final MapEntry(key: name, value: set) in series.entries) {
      test('$theme: $name distinguibili in 4 visioni (ΔE ≥ 10)', () {
        final codes = set.keys.toList();
        for (final (vision, m) in [('normale', _normal), ('protan', protanM), ('deutan', _deutan), ('tritan', tritanM)]) {
          for (var i = 0; i < codes.length; i++) {
            for (var j = i + 1; j < codes.length; j++) {
              final Color a = set[codes[i]]!, b = set[codes[j]]!;
              final d = deltaE2000(labOf(a, m), labOf(b, m));
              expect(d, greaterThanOrEqualTo(10), reason: '$vision ${codes[i]}-${codes[j]}: $d');
            }
          }
        }
      });
    }
  }
}
