// Controlla le regole di AtlasLoader (approvate il 03/12/2026):
// punte e fiamma secondo l'avanzamento, "Riduci animazioni" senza punte,
// comparsa solo dopo mezzo secondo, preferenza "Riduci animazioni" salvata.
import 'package:atlaslantern_flutter/core/widgets/brand/atlas_emblem_painter.dart';
import 'package:atlaslantern_flutter/core/widgets/brand/atlas_loader.dart';
import 'package:atlaslantern_flutter/core/widgets/brand/atlas_loader_look.dart';
import 'package:atlaslantern_flutter/features/settings/domain/appearance_settings.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Finder _paint() =>
    find.descendant(of: find.byType(AtlasLoader), matching: find.byType(CustomPaint));

int _lit(AtlasEmblemLook l) => l.pointsLit.where((p) => p).length;

void main() {
  test('avanzamento noto: una punta ogni quarto, la quarta solo alla fine', () {
    AtlasEmblemLook at(double p) =>
        loaderLook(progress: p, seconds: 0, reduceMotion: false, finished: false);
    expect(_lit(at(0)), 0);
    expect(_lit(at(.25)), 1);
    expect(_lit(at(.5)), 2);
    expect(_lit(at(.99)), 3);
    expect(_lit(at(1)), 4);
    expect(at(1).flame, 1);
  });

  test('avanzamento non noto: una punta alla volta, che gira', () {
    AtlasEmblemLook at(double s) =>
        loaderLook(progress: null, seconds: s, reduceMotion: false, finished: false);
    expect(at(0).pointsLit, [true, false, false, false]);
    expect(at(loaderStepSeconds * 1.5).pointsLit, [false, true, false, false]);
    expect(_lit(loaderLook(
        progress: null, seconds: 3, reduceMotion: false, finished: true)), 4);
  });

  test('riduci animazioni: nessuna punta, la fiamma cresce piano', () {
    final early = loaderLook(progress: null, seconds: .1, reduceMotion: true, finished: false);
    final late = loaderLook(progress: null, seconds: 6, reduceMotion: true, finished: false);
    expect(_lit(early), 0);
    expect(_lit(late), 0);
    expect(late.flame, greaterThan(early.flame));
    expect(late.flame, lessThan(1));
  });

  testWidgets('compare solo dopo mezzo secondo', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Center(child: AtlasLoader()),
    ));
    expect(_paint(), findsNothing);
    await tester.pump(const Duration(milliseconds: 300));
    expect(_paint(), findsNothing);
    await tester.pump(const Duration(milliseconds: 300));
    expect(_paint(), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  test('riduci animazioni: salvato e riletto, spento se manca', () {
    const on = AppearanceSettings(reduceMotion: true);
    expect(AppearanceSettings.fromMap(on.toMap()), on);
    expect(AppearanceSettings.fromMap({}).reduceMotion, isFalse);
  });
}
