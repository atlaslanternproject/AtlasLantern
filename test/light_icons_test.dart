// Icone degli incantesimi e degli oggetti leggibili su TUTTI i fondi (08/12/2026 sera):
// per ogni icona e per ogni fondo di ogni stile (sfondo, sfondo secondario, card; il
// bianco compreso) almeno il 60 % dei pixel visibili ha contrasto ≥ 3 (grafica, WCAG).
// - icone scure (assets/icons/spells, assets/models/items) sui fondi del tema scuro;
// - icone chiare (…_light, create da tool/make_light_icons.dart) sui fondi del chiaro;
// - acromatopsia: lo stesso controllo con icone e fondi convertiti in grigio.
// Con ICON_TABLE=1 stampa il caso peggiore per stile (colonne di contrasti.md).
// Se fallisce dopo aver cambiato uno stile: rilanciare tool/make_light_icons.dart.
import 'dart:io';
import 'dart:math' as math;
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/core/theme/atlas_palette.dart';
import 'package:atlaslantern_flutter/core/theme/atlas_palette_adapt.dart';
import 'package:atlaslantern_flutter/core/theme/atlas_style.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

/// Quota minima di pixel leggibili e contrasto minimo per la grafica.
const double _minShare = 0.60;
const double _minContrast = 3;

/// Pixel "visibili": opachi almeno a metà (i bordi sfumati più tenui non contano).
const int _visibleAlpha = 128;

/// Colori di un'icona con quante volte compaiono (molto più veloce che pixel per pixel).
Map<int, int> _colors(File f) {
  final out = <int, int>{};
  for (final p in img.decodePng(f.readAsBytesSync())!.convert(numChannels: 4)) {
    if (p.a < _visibleAlpha) continue;
    final k = (p.a.toInt() << 24) | (p.r.toInt() << 16) | (p.g.toInt() << 8) | p.b.toInt();
    out[k] = (out[k] ?? 0) + 1;
  }
  return out;
}

/// Grigio con la STESSA luminanza del colore: è ciò che vede chi non distingue i
/// colori (le icone restano colorate nell'app; i fondi invece sono già grigi
/// nell'acromatopsia, atlas_palette_adapt.dart).
Color _gray(Color c) {
  final l = c.withValues(alpha: 1).computeLuminance();
  final v = l <= 0.0031308 ? 12.92 * l : 1.055 * math.pow(l, 1 / 2.4) - 0.055;
  return Color.from(alpha: c.a, red: v, green: v, blue: v);
}

/// Fondi di uno stile: sfondo, sfondo secondario e le card sopra di essi.
List<Color> _grounds(String style, bool light, String vision) {
  final p = buildAppTheme(style: style, light: light, colorVision: vision).extension<AtlasPalette>()!;
  return [
    p.background,
    p.backgroundSecondary,
    Color.alphaBlend(p.surface, p.background),
    Color.alphaBlend(p.surface, p.backgroundSecondary),
  ];
}

/// Quota di pixel leggibili dell'icona sul fondo [bg].
double _share(Map<int, int> colors, Color bg, bool gray) {
  var ok = 0, all = 0;
  colors.forEach((k, n) {
    var c = Color(k);
    if (gray) c = _gray(c);
    if (contrastRatio(c, bg) >= _minContrast) ok += n;
    all += n;
  });
  return all == 0 ? 1 : ok / all;
}

void main() {
  final table = <String, double>{};
  for (final (folder, light) in [
    ('assets/icons/spells', false),
    ('assets/icons/spells_light', true),
    ('assets/models/items', false),
    ('assets/models/items_light', true),
  ]) {
    for (final vision in [colorVisionNone, colorVisionAchromatopsia]) {
      test('$folder${vision == colorVisionNone ? '' : ' in grigio'}: ≥ 60 % dei pixel a contrasto ≥ 3', () {
        final icons = Directory(folder).listSync().whereType<File>().where((f) => f.path.endsWith('.png')).toList()
          ..sort((a, b) => a.path.compareTo(b.path));
        expect(icons, isNotEmpty);
        final grounds = {for (final s in atlasStyles) s.id: _grounds(s.id, light, vision)};
        final fails = <String>[];
        for (final f in icons) {
          final colors = _colors(f);
          grounds.forEach((style, gs) {
            for (final g in gs) {
              final v = _share(colors, g, vision == colorVisionAchromatopsia);
              final key = '$folder|$style|$vision';
              if (v < (table[key] ?? 2)) table[key] = v;
              if (v < _minShare) fails.add('${f.uri.pathSegments.last} $style ${(v * 100).round()} %');
            }
          });
        }
        expect(fails, isEmpty);
      }, timeout: const Timeout(Duration(minutes: 5)));
    }
  }

  tearDownAll(() {
    if (Platform.environment['ICON_TABLE'] != '1') return;
    // ignore: avoid_print
    table.forEach((k, v) => print('$k ${(v * 100).round()} %'));
  });
}
