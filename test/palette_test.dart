// Test della palette (sotto-passo 5): lo scuro è identico a prima, il chiaro ha
// contrasto leggibile (WCAG AA 4,5:1), e nessun widget scrive colori a mano.
// Se fallisce: lib/core/theme/atlas_palette.dart, oppure togliere il colore scritto
// a mano dal file indicato e usare context.atlas.<ruolo>.
import 'dart:io';
import 'dart:math' as math;
import 'package:atlaslantern_flutter/core/theme/atlas_palette.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

double _luminance(Color c) => c.computeLuminance();

double _contrast(Color a, Color b) {
  final la = _luminance(a), lb = _luminance(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  test('scuro: stessi colori usati fino alla v0.6.0', () {
    const d = AtlasPalette.dark;
    expect(d.background, const Color(0xFF071321));
    expect(d.primary, const Color(0xFF4BA0EE));
    expect(d.textPrimary, Colors.white);
    expect(d.textSecondary, Colors.white70);
    expect(d.gold, const Color(0xFFD4AF37));
    expect(d.raisedSurface, const Color(0xFF1B1F2A));
    expect(d.diceStage, const Color(0xFF08111F));
  });

  test('chiaro: testi e pulsanti leggibili (contrasto ≥ 4,5)', () {
    const l = AtlasPalette.light;
    for (final pair in {
      'testo su sfondo': [l.textPrimary, l.background],
      'testo secondario su card': [l.textSecondary, l.surface],
      'testo tenue su card': [l.textMuted, l.surface],
      'azzurro su card': [l.primary, l.surface],
      'testo su pulsante': [l.onPrimary, l.primary],
      'errore su card': [l.error, l.surface],
      'oro su card': [l.gold, l.surface],
    }.entries) {
      expect(_contrast(pair.value[0], pair.value[1]), greaterThanOrEqualTo(4.5),
          reason: pair.key);
    }
  });

  test('contrasti del 08/12/2026: pulsanti scuri, ritocchi del chiaro, testo su rosso', () {
    const d = AtlasPalette.dark, l = AtlasPalette.light;
    expect(_contrast(d.onPrimary, d.primary), greaterThanOrEqualTo(4.5), reason: 'pulsante scuro');
    for (final pair in {
      'successo chiaro': [l.success, l.background],
      'avviso chiaro': [l.warning, l.background],
      'tenue su sfondo': [l.textMuted, l.background],
    }.entries) {
      expect(_contrast(pair.value[0], pair.value[1]), greaterThanOrEqualTo(4.5), reason: pair.key);
    }
    // Sui pulsanti rossi readableOn sceglie il testo chiaro, che si legge meglio.
    for (final p in [d, l]) {
      final on = p.readableOn(p.errorStrong);
      expect(_contrast(on, p.errorStrong), greaterThanOrEqualTo(4.5));
    }
  });

  test('nessun colore scritto a mano fuori dal tema', () {
    // Eccezioni: il tema stesso e i testi generati.
    const allowed = [
      'lib/core/theme/',
      'lib/l10n/',
    ];
    final bad = RegExp(r'Color\(0x|Colors\.(white|black|red|amber|blue|grey|green|lightBlue)');
    final offenders = <String>[];
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
      final path = f.path.replaceAll('\\', '/');
      if (!path.endsWith('.dart') || allowed.any(path.contains)) continue;
      final lines = f.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (bad.hasMatch(lines[i])) offenders.add('$path:${i + 1}');
      }
    }
    expect(offenders, isEmpty);
  });
}
