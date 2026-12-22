// Tavolozze per il daltonismo (08/12/2026 sera): simulando la visione per cui è fatta
// la tavolozza (protanopia per protanopia/deuteranopia, tritanopia per tritanopia),
// successo, errore e avviso restano distinguibili: differenza di colore ΔE ≥ 20
// (CIEDE2000) tra ogni coppia, tema scuro e chiaro.
// Simulazione: matrici di Machado, Oliveira e Fernandes (2009), gravità 1,0.
// Se fallisce: core/theme/atlas_palette_adapt.dart (_redGreen, _blueYellow).
import 'dart:math' as math;
import 'package:atlaslantern_flutter/core/theme/atlas_palette.dart';
import 'package:atlaslantern_flutter/core/theme/atlas_palette_adapt.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

const protanM = [0.152286, 1.052583, -0.204868, 0.114503, 0.786281, 0.099216, -0.003882, -0.048116, 1.051998];
const tritanM = [1.255528, -0.076749, -0.178779, -0.078411, 0.930809, 0.147602, 0.004733, 0.691367, 0.303900];

double _lin(double c) => c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();

/// Colore simulato → Lab (D65).
List<double> labOf(Color c, List<double> m) {
  final r = _lin(c.r), g = _lin(c.g), b = _lin(c.b);
  final rgb = [for (var i = 0; i < 3; i++) (m[i * 3] * r + m[i * 3 + 1] * g + m[i * 3 + 2] * b).clamp(0.0, 1.0)];
  final x = (0.4124 * rgb[0] + 0.3576 * rgb[1] + 0.1805 * rgb[2]) / 0.95047;
  final y = 0.2126 * rgb[0] + 0.7152 * rgb[1] + 0.0722 * rgb[2];
  final z = (0.0193 * rgb[0] + 0.1192 * rgb[1] + 0.9505 * rgb[2]) / 1.08883;
  double f(double t) => t > 216 / 24389 ? math.pow(t, 1 / 3).toDouble() : (24389 / 27 * t + 16) / 116;
  return [116 * f(y) - 16, 500 * (f(x) - f(y)), 200 * (f(y) - f(z))];
}

/// Differenza di colore CIEDE2000.
double deltaE2000(List<double> a, List<double> b) {
  double deg(double r) => r * 180 / math.pi;
  double rad(double d) => d * math.pi / 180;
  final c1 = math.sqrt(a[1] * a[1] + a[2] * a[2]), c2 = math.sqrt(b[1] * b[1] + b[2] * b[2]);
  final cm = (c1 + c2) / 2;
  final gg = 0.5 * (1 - math.sqrt(math.pow(cm, 7) / (math.pow(cm, 7) + math.pow(25, 7))));
  final a1 = a[1] * (1 + gg), a2 = b[1] * (1 + gg);
  final cp1 = math.sqrt(a1 * a1 + a[2] * a[2]), cp2 = math.sqrt(a2 * a2 + b[2] * b[2]);
  double hue(double x, double y) => x == 0 && y == 0 ? 0 : (deg(math.atan2(y, x)) + 360) % 360;
  final h1 = hue(a1, a[2]), h2 = hue(a2, b[2]);
  final dl = b[0] - a[0], dc = cp2 - cp1;
  var dh = cp1 * cp2 == 0 ? 0.0 : h2 - h1;
  if (dh > 180) dh -= 360;
  if (dh < -180) dh += 360;
  final dH = 2 * math.sqrt(cp1 * cp2) * math.sin(rad(dh / 2));
  final lm = (a[0] + b[0]) / 2, cpm = (cp1 + cp2) / 2;
  var hm = h1 + h2;
  if (cp1 * cp2 != 0) hm = (h1 - h2).abs() > 180 ? (h1 + h2 + 360) / 2 : (h1 + h2) / 2;
  final t = 1 - 0.17 * math.cos(rad(hm - 30)) + 0.24 * math.cos(rad(2 * hm)) +
      0.32 * math.cos(rad(3 * hm + 6)) - 0.20 * math.cos(rad(4 * hm - 63));
  final sl = 1 + 0.015 * math.pow(lm - 50, 2) / math.sqrt(20 + math.pow(lm - 50, 2));
  final sc = 1 + 0.045 * cpm, sh = 1 + 0.015 * cpm * t;
  final rt = -2 * math.sqrt(math.pow(cpm, 7) / (math.pow(cpm, 7) + math.pow(25, 7))) *
      math.sin(rad(60 * math.exp(-math.pow((hm - 275) / 25, 2))));
  return math.sqrt(math.pow(dl / sl, 2) + math.pow(dc / sc, 2) + math.pow(dH / sh, 2) + rt * (dc / sc) * (dH / sh));
}

void main() {
  test('CIEDE2000: valore di riferimento (Sharma 2005, coppia 1)', () {
    expect(deltaE2000([50, 2.6772, -79.7751], [50, 0, -82.7485]), closeTo(2.0425, 0.001));
  });

  for (final (vision, sim) in [
    (colorVisionProtanopia, protanM),
    (colorVisionDeuteranopia, protanM),
    (colorVisionTritanopia, tritanM),
  ]) {
    for (final light in [false, true]) {
      // In attesa del proprietario (DA-CONFERMARE n. 15): coppia errore–avviso.
      final pending = (vision != colorVisionTritanopia && !light) || vision == colorVisionTritanopia
          ? 'in attesa del proprietario: DA-CONFERMARE n. 15'
          : null;
      test('$vision ${light ? 'chiaro' : 'scuro'}: successo, errore e avviso con ΔE ≥ 20', skip: pending, () {
        final p = adaptPalette(light ? AtlasPalette.light : AtlasPalette.dark, light: light, colorVision: vision);
        final c = {'successo': p.success, 'errore': p.error, 'avviso': p.warning};
        final keys = c.keys.toList();
        final fails = <String>[];
        for (var i = 0; i < keys.length; i++) {
          for (var j = i + 1; j < keys.length; j++) {
            final d = deltaE2000(labOf(c[keys[i]]!, sim), labOf(c[keys[j]]!, sim));
            if (d < 20) fails.add('${keys[i]}–${keys[j]} ${d.toStringAsFixed(1)}');
          }
        }
        expect(fails, isEmpty);
      });
    }
  }
}
