// Q11-5 (09/12/2026) — Stili delle classi: texture e bordi propri (tranne il Bardo),
// simbolo grande solo nelle pagine principali, bagliore al tocco dei pulsanti (spento con
// "Riduci animazioni"), titoli leggibili AAA anche sopra la texture più forte.
// Con CLASS_TABLE=1 stampa la tabella dei contrasti (per il resoconto).
// Se fallisce: core/widgets/layout/class_decor/ o core/theme/class_glow_splash.dart.
import 'dart:io';
import 'dart:ui' as ui;
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/core/theme/atlas_layout.dart';
import 'package:atlaslantern_flutter/core/theme/atlas_palette.dart';
import 'package:atlaslantern_flutter/core/theme/atlas_selection.dart';
import 'package:atlaslantern_flutter/core/theme/atlas_style.dart';
import 'package:atlaslantern_flutter/core/theme/class_glow_splash.dart';
import 'package:atlaslantern_flutter/core/widgets/class_symbols/class_symbol_badge.dart';
import 'package:atlaslantern_flutter/core/widgets/layout/atlas_texture.dart';
import 'package:atlaslantern_flutter/core/widgets/layout/class_decor/class_borders.dart';
import 'package:atlaslantern_flutter/core/widgets/layout/class_decor/class_decor_layer.dart';
import 'package:atlaslantern_flutter/core/widgets/layout/class_decor/class_textures.dart';
import 'package:atlaslantern_flutter/core/widgets/navigation/atlas_settings_header.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Opacità più alta della texture delle classi (class_textures.dart: numero "a" massimo).
const double _maxTextureAlpha = .1;

Widget _header(String style, {VoidCallback? onBack, ThemeData? theme}) => MaterialApp(
      theme: theme ?? buildAppTheme(style: style),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: AtlasTextureScope(
        kind: style,
        child: Scaffold(body: AtlasSettingsHeader(title: 'Titolo', onBack: onBack)),
      ),
    );

void main() {
  test('texture e bordi propri per tutte le classi tranne il Bardo', () {
    final withDecor = [for (final s in atlasStyles) if (hasClassDecor(s.id)) s.id];
    expect(withDecor, hasLength(11));
    expect(withDecor, isNot(contains(styleBard)));
    for (final s in [textureParchment, textureStone, textureNone]) {
      expect(hasClassDecor(s), isFalse, reason: s);
    }
    // I bordi stanno nella striscia esterna, prima del margine dove iniziano i testi.
    for (final w in [412.0, 800.0, 1440.0]) {
      expect(classBorderWidth(w), lessThan(AtlasLayout.pageMargin(w)));
    }
  });

  test('ogni texture e ogni bordo si disegna senza errori (telefono e computer)', () {
    for (final s in atlasStyles.where((s) => hasClassDecor(s.id))) {
      for (final size in [const Size(412, 900), const Size(1440, 900)]) {
        final rec = ui.PictureRecorder();
        final k = Canvas(rec);
        paintClassTexture(k, size, s.id, s.accent!);
        paintClassBorders(k, size, s.id, s.accent!);
        rec.endRecording().dispose();
      }
    }
  });

  test('titoli AAA (≥ 7) e sottotitoli ≥ 4,5 anche sopra la texture più forte', () {
    final table = StringBuffer('| Stile | Tema | Titolo | Sottotitolo |\n|---|---|---|---|\n');
    final fails = <String>[];
    for (final s in atlasStyles.where((s) => hasClassDecor(s.id))) {
      for (final light in [false, true]) {
        final p = buildAppTheme(style: s.id, light: light).extension<AtlasPalette>()!;
        final grounds = [
          for (final bg in [p.background, p.backgroundSecondary])
            Color.alphaBlend(p.textureInk.withValues(alpha: _maxTextureAlpha * sceneStrength), bg),
        ];
        double worst(Color c) => grounds.map((g) => contrastRatio(c, g)).reduce((a, b) => a < b ? a : b);
        final t = worst(p.textPrimary), sub = worst(p.textSecondary);
        table.writeln('| ${s.id} | ${light ? 'chiaro' : 'scuro'} | ${t.toStringAsFixed(1)} | ${sub.toStringAsFixed(1)} |');
        if (t < 7 || sub < 4.5) fails.add('${s.id} ${light ? 'chiaro' : 'scuro'}');
      }
    }
    if (Platform.environment['CLASS_TABLE'] == '1') {
      // ignore: avoid_print
      print(table);
    }
    expect(fails, isEmpty);
  });

  testWidgets('simbolo grande solo nelle pagine principali e mai per il Bardo', (tester) async {
    Finder painted() => find.descendant(of: find.byType(ClassSymbolBadge), matching: find.byType(CustomPaint));
    await tester.pumpWidget(_header(styleWarlock));
    expect(painted(), findsWidgets);
    await tester.pumpWidget(_header(styleWarlock, onBack: () {}));
    expect(find.byType(ClassSymbolBadge), findsNothing);
    await tester.pumpWidget(_header(styleBard));
    expect(painted(), findsNothing);
    await tester.pumpWidget(_header(textureParchment));
    expect(painted(), findsNothing);
  });

  test('bagliore al tocco: classi sì, Bardo e stili di Atlas no; segue "Riduci animazioni"', () {
    InteractiveInkFeatureFactory? splash(String style, {bool reduce = false}) =>
        buildAppTheme(style: style, reduceMotion: reduce).filledButtonTheme.style?.splashFactory;
    expect(splash(styleWarlock), isA<ClassGlowSplashFactory>());
    expect(buildAppTheme(style: styleFighter).elevatedButtonTheme.style?.splashFactory, isA<ClassGlowSplashFactory>());
    expect(splash(styleBard), isNull);
    expect(splash(textureParchment), isNull);
    expect((splash(styleWarlock, reduce: true)! as ClassGlowSplashFactory).reduceMotion, isTrue);
  });

  testWidgets('tocco di un pulsante con il bagliore: parte e finisce in 500 ms', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: buildAppTheme(style: styleWarlock),
      home: Scaffold(body: Center(child: FilledButton(onPressed: () {}, child: const Text('Vai')))),
    ));
    await tester.tap(find.byType(FilledButton));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
