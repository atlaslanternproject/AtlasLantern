// Test di Accessibilità (03/12/2026): tavolozze per il daltonismo e alto
// contrasto, salvataggio delle scelte ed etichette per i lettori di schermo
// su tutti i pulsanti a sola icona dell'app.
import 'dart:io';
import 'package:atlaslantern_flutter/core/theme/atlas_palette.dart';
import 'package:atlaslantern_flutter/core/theme/atlas_palette_adapt.dart';
import 'package:atlaslantern_flutter/features/settings/domain/appearance_settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const dark = AtlasPalette.dark;

  test('senza scelte la palette resta identica', () {
    expect(adaptPalette(dark, light: false), same(dark));
  });

  test('protanopia e deuteranopia: riuscito ed errore cambiano tinta', () {
    for (final mode in [colorVisionProtanopia, colorVisionDeuteranopia]) {
      final p = adaptPalette(dark, light: false, colorVision: mode);
      expect(p.success, isNot(dark.success));
      expect(p.error, isNot(dark.error));
      expect(p.primary, dark.primary); // il resto non cambia
    }
  });

  test('tritanopia: avviso diverso', () {
    final p = adaptPalette(AtlasPalette.light, light: true, colorVision: colorVisionTritanopia);
    expect(p.warning, isNot(AtlasPalette.light.warning));
  });

  test('acromatopsia: colori con significato in grigio', () {
    final p = adaptPalette(dark, light: false, colorVision: colorVisionAchromatopsia);
    for (final c in [p.primary, p.success, p.error, p.gold, p.warning]) {
      expect(c.r, closeTo(c.g, 0.001));
      expect(c.g, closeTo(c.b, 0.001));
    }
  });

  test('alto contrasto: testi secondari più chiari sullo scuro', () {
    final p = adaptPalette(dark, light: false, highContrast: true);
    expect(p.textMuted.a, greaterThan(dark.textMuted.a));
    expect(p.border, isNot(dark.border));
  });

  test('le scelte si salvano e i valori sbagliati tornano ai predefiniti', () {
    const s = AppearanceSettings(colorVision: colorVisionTritanopia, highContrast: true);
    expect(AppearanceSettings.fromMap(s.toMap()), s);
    final bad = AppearanceSettings.fromMap({'colorVision': 'boh', 'highContrast': 'si'});
    expect(bad.colorVision, colorVisionNone);
    expect(bad.highContrast, isFalse);
  });

  test('ogni IconButton ha un tooltip (etichetta per i lettori di schermo)', () {
    final missing = <String>[];
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
      if (!f.path.endsWith('.dart')) continue;
      final src = f.readAsStringSync();
      for (final m in RegExp(r'IconButton(\.\w+)?\(').allMatches(src)) {
        if (m.group(1) == '.styleFrom') continue; // è uno stile, non un pulsante
        // Cerca "tooltip:" nelle righe successive dello stesso pulsante.
        final end = (m.start + 600).clamp(0, src.length);
        final chunk = src.substring(m.start, end);
        final close = chunk.indexOf('icon:');
        final scope = close < 0 ? chunk : chunk.substring(0, close + 200 > chunk.length ? chunk.length : close + 200);
        if (!scope.contains('tooltip:')) missing.add(f.path);
      }
    }
    expect(missing, isEmpty);
  });
}
