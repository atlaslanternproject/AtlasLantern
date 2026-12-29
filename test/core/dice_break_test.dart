// FALLIMENTO CRITICO: il dado si spezza a metà (mockup 28/12/2026). Con l'1 naturale le due
// metà si allontanano; un tocco salta l'animazione; con "Riduci animazioni" il dado è già
// spezzato e fermo; il critico resta come prima (nessun dado spezzato); a 320 px con testo al
// 200% e nei temi scuro e chiaro nessun errore, con ogni dado.
// Se fallisce: core/dice/widgets/dice_break.dart o dice_roll_effects.dart.
import 'package:atlaslantern_flutter/core/dice/dice_service.dart';
import 'package:atlaslantern_flutter/core/dice/dice_type.dart';
import 'package:atlaslantern_flutter/core/dice/widgets/dice_break.dart';
import 'package:atlaslantern_flutter/core/dice/widgets/dice_roll_result_view.dart';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester t, int natural,
    {bool still = false, double width = 412, double text = 1, bool light = false}) async {
  t.view.physicalSize = Size(width, 900);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    theme: buildAppTheme(light: light),
    locale: const Locale('it'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (c, w) => MediaQuery(
      data: MediaQuery.of(c).copyWith(disableAnimations: still, textScaler: TextScaler.linear(text)),
      child: w!,
    ),
    // Dado fisico: niente numeri che girano prima del risultato.
    home: Scaffold(
      body: SingleChildScrollView(
        child: DiceRollResultView(result: DiceService.fromDice(DiceType.d20, [natural], modifier: 5), physical: true),
      ),
    ),
  ));
}

double _progress(WidgetTester t) => t.widget<DiceBreak>(find.byType(DiceBreak)).progress;

void main() {
  testWidgets('1 naturale: le due metà si allontanano, poi restano ferme', (t) async {
    await _pump(t, 1);
    expect(find.byType(DiceBreak), findsOneWidget);
    expect(find.text('Fallimento critico'), findsOneWidget);
    await t.pump(const Duration(milliseconds: 300));
    final mid = _progress(t);
    expect(mid, greaterThan(0));
    expect(mid, lessThan(1));
    await t.pumpAndSettle();
    expect(_progress(t), 1);
  });

  testWidgets('un tocco salta l\'animazione', (t) async {
    await _pump(t, 1);
    await t.pump(const Duration(milliseconds: 50));
    await t.tap(find.byKey(const Key('dice-break')));
    await t.pump();
    expect(_progress(t), 1);
  });

  testWidgets('Riduci animazioni: dado già spezzato e fermo', (t) async {
    await _pump(t, 1, still: true);
    await t.pump();
    expect(_progress(t), 1);
    expect(t.hasRunningAnimations, isFalse);
  });

  testWidgets('critico e tiri normali: nessun dado spezzato', (t) async {
    await _pump(t, 20);
    await t.pumpAndSettle();
    expect(find.byType(DiceBreak), findsNothing);
    expect(find.text('Critico!'), findsOneWidget);
    await _pump(t, 7);
    await t.pumpAndSettle();
    expect(find.byType(DiceBreak), findsNothing);
  });

  for (final light in [false, true]) {
    testWidgets('320 px con testo al 200%, ogni dado, tema ${light ? 'chiaro' : 'scuro'}: niente fuori schermo', (t) async {
      await _pump(t, 1, width: 320, text: 2, light: light);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      for (final type in DiceType.values) {
        await t.pumpWidget(MaterialApp(
          theme: buildAppTheme(light: light),
          home: Scaffold(body: Center(child: DiceBreak(type: type, progress: 1))),
        ));
        expect(t.takeException(), isNull, reason: type.name);
      }
    });
  }
}
