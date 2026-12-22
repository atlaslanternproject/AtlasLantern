// Card e scelta attiva (08/12/2026 sera): per OGNI stile × tema (Pietra, Pergamena e
// Nessuno compresi) il fondo reale della card, normale e selezionata, si calcola sul
// caso peggiore (tinta dello sfondo + scena al massimo, atlas_selection.dart).
// Titolo e descrizione ≥ 4,5; icone e spunta ≥ 3. Anche con daltonismo e alto contrasto.
// Con STYLE_TABLE=1 stampa i valori (colonna "card selezionata" di contrasti.md).
// Se fallisce: core/theme/atlas_selection.dart (cardCover, selectionTintMin).
import 'dart:io';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/core/theme/atlas_palette.dart';
import 'package:atlaslantern_flutter/core/theme/atlas_palette_adapt.dart';
import 'package:atlaslantern_flutter/core/theme/atlas_selection.dart';
import 'package:atlaslantern_flutter/core/theme/atlas_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

AtlasPalette _palette(String style, bool light, {String vision = colorVisionNone, bool hc = false}) =>
    buildAppTheme(style: style, light: light, colorVision: vision, highContrast: hc)
        .extension<AtlasPalette>()!;

double _worst(Color c, List<Color> on) =>
    on.map((g) => contrastRatio(c, g)).reduce((a, b) => a < b ? a : b);

String _f(double v) => v.toStringAsFixed(1).replaceAll('.', ',');

void main() {
  final table = StringBuffer('| Stile | Tema | Card (testo) | Card selezionata (testo) | Tinta |\n|---|---|---|---|---|\n');
  for (final s in atlasStyles) {
    for (final light in [false, true]) {
      test('${s.id} ${light ? 'chiaro' : 'scuro'}: card e scelta attiva leggibili', () {
        for (final (vision, hc) in [
          (colorVisionNone, false),
          (colorVisionNone, true),
          (colorVisionProtanopia, false),
          (colorVisionTritanopia, false),
          (colorVisionAchromatopsia, false),
        ]) {
          final p = _palette(s.id, light, vision: vision, hc: hc);
          final why = '${s.id} $vision hc=$hc';
          final card = cardGrounds(p);
          // Q11-1: testo principale e secondario 7, tenue 4,5.
          final cardText = [p.textPrimary, p.textSecondary].map((c) => _worst(c, card)).reduce((a, b) => a < b ? a : b);
          expect(cardText, greaterThanOrEqualTo(7), reason: '$why card');
          expect(_worst(p.textMuted, card), greaterThanOrEqualTo(4.5), reason: '$why card tenue');
          final sel = p.selection;
          final g = AtlasSelection.grounds(p, sel.tint);
          final selText = _worst(sel.title, g) < _worst(sel.body, g) ? _worst(sel.title, g) : _worst(sel.body, g);
          expect(selText, greaterThanOrEqualTo(selectionTextMin), reason: '$why selezionata');
          expect(_worst(sel.icon, g), greaterThanOrEqualTo(3), reason: '$why spunta');
          expect(sel.tint, inInclusiveRange(selectionTintMin, selectionTintMax));
          if (vision == colorVisionNone && !hc) {
            table.writeln('| ${s.id} | ${light ? 'chiaro' : 'scuro'} | ${_f(cardText)} | ${_f(selText)} | ${(sel.tint * 100).round()} % |');
          }
        }
      });
    }
  }

  test('barra laterale: la voce attiva (fondo tinto) si legge in ogni stile', () {
    final fails = <String>[];
    for (final s in atlasStyles) {
      for (final light in [false, true]) {
        final p = _palette(s.id, light);
        final bg = Color.alphaBlend(p.navHighlight, p.raisedSurface);
        final v = contrastRatio(p.navActive, bg);
        if (v < 4.5) fails.add('${s.id} ${light ? 'chiaro' : 'scuro'} ${v.toStringAsFixed(2)}');
      }
    }
    expect(fails, isEmpty);
  });

  tearDownAll(() {
    // ignore: avoid_print
    if (Platform.environment['STYLE_TABLE'] == '1') print(table);
  });
}
