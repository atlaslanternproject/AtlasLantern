// PROTOTIPO dadi 3D disegnati (modalità sviluppatore, 07/12/2026): forme corrette,
// il dado si ferma SEMPRE con la faccia del risultato verso chi guarda, resta dentro
// lo schermo, "Riduci animazioni" lo mostra subito fermo.
// Se fallisce: lib/core/dice/prototype/ (dice_mesh, dice_physics, dice_roll_overlay).
import 'dart:math' as math;
import 'package:atlaslantern_flutter/core/dice/dice_type.dart';
import 'package:atlaslantern_flutter/core/dice/prototype/dice_math.dart';
import 'package:atlaslantern_flutter/core/dice/prototype/dice_mesh.dart';
import 'package:atlaslantern_flutter/core/dice/prototype/dice_physics.dart';
import 'package:atlaslantern_flutter/core/dice/prototype/dice_roll_overlay.dart';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final (name, mesh, faces, sum) in [('d6', DiceMesh.d6, 6, 7), ('d20', DiceMesh.d20, 20, 21)]) {
    test('$name: $faces facce verso l\'esterno, numeri 1–$faces, opposte = $sum', () {
      expect(mesh.faces.length, faces);
      expect(mesh.faces.map((f) => f.value).toSet(), {for (var v = 1; v <= faces; v++) v});
      for (final f in mesh.faces) {
        expect(mesh.normal(f).dot(mesh.center(f)), greaterThan(0), reason: 'faccia ${f.value}');
        final opposite = mesh.faces.firstWhere(
            (o) => mesh.normal(o).dot(mesh.normal(f)) < -0.999);
        expect(f.value + opposite.value, sum);
      }
    });

    test('$name: si ferma sempre sul risultato, dentro lo schermo', () {
      for (var seed = 0; seed < 40; seed++) {
        final result = seed % faces + 1;
        final p = DicePhysics(
          mesh: mesh,
          result: result,
          area: const Size(390, 800),
          radius: 60,
          random: math.Random(seed),
        );
        while (!p.done) {
          p.step(1 / 120);
          expect(p.position.dx, inInclusiveRange(60, 330));
          expect(p.position.dy, inInclusiveRange(60, 740));
        }
        final front = mesh.faces.reduce((a, b) =>
            p.orientation.rotate(mesh.normal(a)).z > p.orientation.rotate(mesh.normal(b)).z ? a : b);
        expect(front.value, result, reason: 'seed $seed');
        expect(p.orientation.rotate(mesh.normal(front)).z, greaterThan(0.9)); // inclinato apposta
      }
    });
  }

  test('Quat.between porta una direzione sull\'altra (anche opposte)', () {
    for (final v in [const Vec3(1, 2, 3), const Vec3(0, 0, -1), const Vec3(0, 0, 1)]) {
      final r = Quat.between(v, const Vec3(0, 0, 1)).rotate(v.normalized);
      expect(r.z, closeTo(1, 1e-9));
    }
  });

  testWidgets('Riduci animazioni: dado già fermo, risultato annunciato', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: appTheme,
      locale: const Locale('it'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const MediaQuery(
        data: MediaQueryData(disableAnimations: true, size: Size(400, 800)),
        child: DiceRollOverlay(type: DiceType.d20, result: 17),
      ),
    ));
    await tester.pump();
    expect(find.text('d20: 17'), findsOneWidget);
    expect(find.text('Tocca per chiudere'), findsOneWidget);
  });
}
