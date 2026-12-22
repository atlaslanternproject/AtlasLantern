// Lucien non si sposta (bug del 09/12/2026): stessa posizione sullo schermo con ogni
// espressione e con il fumetto in basso o in alto (atTop), su telefono e computer;
// ogni immagine del set mascotte_v3 poggia sul bordo in basso (stesso punto d'appoggio).
// Se fallisce: features/mascot/presentation/lucien_scene.dart, core/widgets/mascot/
// atlas_mascot.dart o le immagini in assets/mascot (script risorse/Lucien Vael/webp_v3.mjs).
import 'dart:io';
import 'dart:ui' as ui;
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/core/widgets/mascot/atlas_speech_bubble.dart';
import 'package:atlaslantern_flutter/core/widgets/mascot/lucien_mood.dart';
import 'package:atlaslantern_flutter/features/mascot/presentation/lucien_scene.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _scene(LucienMood mood, {bool atTop = false, String text = 'Ciao.'}) => ProviderScope(
      child: MaterialApp(
        theme: buildAppTheme(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: LucienScene(
          mood: mood,
          atTop: atTop,
          bubble: AtlasSpeechBubble(speaker: 'Lucien', text: text),
        ),
      ),
    );

Rect _lucien(WidgetTester t) => t.getRect(find.byKey(const Key('lucien-scene-mascot')));

void main() {
  for (final size in [const Size(412, 900), const Size(1440, 900)]) {
    testWidgets('stessa posizione con ogni espressione e fumetto (${size.width.toInt()} px)', (t) async {
      await t.binding.setSurfaceSize(size);
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(_scene(LucienMood.neutro));
      await t.pumpAndSettle();
      final home = _lucien(t);
      expect(home.bottom, greaterThan(size.height - 60)); // in basso
      for (final m in LucienMood.values) {
        for (final atTop in [false, true]) {
          for (final text in ['Breve.', List.filled(30, 'Una frase lunga del fumetto.').join(' ')]) {
            await t.pumpWidget(_scene(m, atTop: atTop, text: text));
            await t.pump(const Duration(milliseconds: 90)); // a metà del cambio di espressione
            expect(_lucien(t), home, reason: '${m.name} atTop=$atTop');
            await t.pumpAndSettle();
            expect(_lucien(t), home, reason: '${m.name} atTop=$atTop');
          }
        }
      }
    });
  }

  testWidgets('ogni immagine poggia sul bordo in basso, al centro', (t) async {
    await t.runAsync(() async {
      for (final m in LucienMood.values) {
        final codec = await ui.instantiateImageCodec(File(m.asset).readAsBytesSync());
        final img = (await codec.getNextFrame()).image;
        final data = (await img.toByteData())!;
        int alpha(int x, int y) => data.getUint8((y * img.width + x) * 4 + 3);
        final y = img.height - 1;
        final full = [for (var x = 0; x < img.width; x++) if (alpha(x, y) > 128) x];
        expect(full, isNotEmpty, reason: '${m.asset}: niente in basso');
        // La base del busto copre il centro dell'immagine.
        expect(full.first < img.width / 2 && full.last > img.width / 2, isTrue, reason: m.asset);
      }
    });
  });
}
