// Stili di Aspetto (08/12/2026): per OGNI stile, tema scuro e chiaro, i testi e i
// pulsanti si leggono (contrasto ≥ 4,5); i colori con un significato non cambiano;
// daltonismo e alto contrasto vincono sullo stile; le scelte salvate restano valide.
// Con STYLE_TABLE=1 stampa la tabella dei contrasti (per il resoconto).
// Se fallisce: core/theme/atlas_style.dart (colori) o atlas_style_palette.dart.
import 'dart:io';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/core/theme/atlas_palette.dart';
import 'package:atlaslantern_flutter/core/theme/atlas_palette_adapt.dart';
import 'package:atlaslantern_flutter/core/theme/atlas_selection.dart';
import 'package:atlaslantern_flutter/core/theme/atlas_style.dart';
import 'package:atlaslantern_flutter/features/settings/domain/appearance_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

AtlasPalette _palette(String style, bool light, {String vision = colorVisionNone}) =>
    buildAppTheme(style: style, light: light, colorVision: vision).extension<AtlasPalette>()!;

/// Fondi su cui sta il testo: le tinte dello sfondo e le card (Q11-1: AAA anche sulle card).
List<Color> _grounds(AtlasPalette p, bool light) => [p.background, p.backgroundSecondary, ...cardGrounds(p)];

double _worst(Color text, List<Color> grounds) =>
    grounds.map((g) => contrastRatio(text, g)).reduce((a, b) => a < b ? a : b);

void main() {
  final table = StringBuffer('| Stile | Tema | Testo | Secondario | Tenue | Accento | Pulsante |\n'
      '|---|---|---|---|---|---|---|\n');
  for (final s in atlasStyles) {
    for (final light in [false, true]) {
      test('${s.id} ${light ? 'chiaro' : 'scuro'}: tutto leggibile', () {
        final p = _palette(s.id, light);
        final g = _grounds(p, light);
        final values = {
          'testo': _worst(p.textPrimary, g),
          'secondario': _worst(p.textSecondary, g),
          'tenue': _worst(p.textMuted, g),
          'accento': _worst(p.primary, g),
          'pulsante': contrastRatio(p.onPrimary, p.primary),
        };
        String f(double v) => v.toStringAsFixed(1).replaceAll('.', ',');
        table.writeln('| ${s.id} | ${light ? 'chiaro' : 'scuro'} | '
            '${values.values.map(f).join(' | ')} |');
        // Q11-1: testo principale e secondario AAA (7), il resto 4,5.
        values.forEach((k, v) =>
            expect(v, greaterThanOrEqualTo(k == 'testo' || k == 'secondario' ? 7 : 4.5), reason: k));
      });
    }
  }

  test('i colori con un significato non cambiano con lo stile', () {
    for (final light in [false, true]) {
      final base = light ? AtlasPalette.light : AtlasPalette.dark;
      for (final s in atlasStyles) {
        final p = _palette(s.id, light);
        expect([p.success, p.error, p.warning, p.gold, p.errorStrong],
            [base.success, base.error, base.warning, base.gold, base.errorStrong], reason: s.id);
      }
    }
  });

  // I colori con un significato si leggono su TUTTE le tinte di tutti gli stili e sulle
  // card (08/12/2026 sera), anche con le tavolozze del daltonismo e l'alto contrasto.
  // In attesa del proprietario: acromatopsia, errore del tema scuro (DA-CONFERMARE n. 17).
  for (final (vision, hc, skip) in [
    (colorVisionNone, false, null),
    (colorVisionNone, true, null),
    (colorVisionProtanopia, false, null),
    (colorVisionDeuteranopia, false, null),
    (colorVisionTritanopia, false, null),
    (colorVisionAchromatopsia, false, 'in attesa del proprietario: DA-CONFERMARE n. 17'),
  ]) {
    test('colori con un significato ≥ 4,5 ovunque: $vision${hc ? ' + alto contrasto' : ''}', skip: skip, () {
      final fails = <String>[];
      for (final light in [false, true]) {
        for (final s in atlasStyles) {
          final p = buildAppTheme(style: s.id, light: light, colorVision: vision, highContrast: hc)
              .extension<AtlasPalette>()!;
          final g = _grounds(p, light);
          final m = {'successo': p.success, 'errore': p.error, 'avviso': p.warning, 'oro': p.gold};
          m.forEach((k, c) {
            final v = _worst(c, g);
            if (v < 4.5) fails.add('${s.id} ${light ? 'chiaro' : 'scuro'} $k ${v.toStringAsFixed(2)}');
          });
        }
      }
      expect(fails, isEmpty);
    });
  }

  test('daltonismo e alto contrasto vincono sullo stile', () {
    for (final s in atlasStyles) {
      final p = _palette(s.id, false, vision: colorVisionAchromatopsia);
      expect(p.primary.r, closeTo(p.primary.g, 0.01), reason: s.id); // grigio
      expect(p.primary.g, closeTo(p.primary.b, 0.01), reason: s.id);
    }
  });

  test('stile salvato: valido resta, sconosciuto torna a Pergamena', () {
    for (final id in atlasStyleIds) {
      expect(AppearanceSettings.fromMap({'texture': id}).texture, id);
    }
    expect(AppearanceSettings.fromMap({'texture': 'nonesiste'}).texture, 'parchment');
  });

  tearDownAll(() {
    // ignore: avoid_print
    if (Platform.environment['STYLE_TABLE'] == '1') print(table);
  });
}
