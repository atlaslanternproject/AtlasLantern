// F5.2 — caso 5, USCITA: se ci sono modifiche non ancora online compare l'avviso con
// "Riconnettiti e riprova" ed "Esci comunque"; "Resta" non esce. Dopo l'uscita la pulizia
// del dispositivo è quella di device_wipe_test.dart (+ la copia di Firestore svuotata).
// Se fallisce: lib/features/settings/presentation/widgets/account/unsynced_logout.dart.
import 'package:atlaslantern_flutter/features/auth/providers/auth_controller.dart';
import 'package:atlaslantern_flutter/features/settings/presentation/widgets/account/logout_button.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Controller extends Fake implements AuthController {
  _Controller(this.pending);
  List<bool> pending; // risposta a ogni controllo, in ordine (l'ultima si ripete)
  int checks = 0;
  int logouts = 0;

  @override
  Future<bool> hasUnsyncedChanges() async =>
      pending[checks++ < pending.length ? checks - 1 : pending.length - 1];

  @override
  Future<void> logout() async => logouts++;
}

Future<_Controller> _pressExit(WidgetTester t, List<bool> pending) async {
  final c = _Controller(pending);
  // Schermo alto: con il carattere dei test (più largo) i tre pulsanti vanno a capo.
  t.view.physicalSize = const Size(800, 1400);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(ProviderScope(
    overrides: [authControllerProvider.overrideWithValue(c)],
    child: const MaterialApp(
      locale: Locale('it'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: LogoutButton()),
    ),
  ));
  await t.tap(find.byType(LogoutButton));
  await t.pumpAndSettle();
  await t.tap(find.text('Esci')); // conferma di sempre
  await t.pumpAndSettle();
  return c;
}

void main() {
  testWidgets('niente in sospeso: esce subito, nessun avviso', (t) async {
    final c = await _pressExit(t, [false]);
    expect(find.text('Modifiche non ancora salvate online'), findsNothing);
    expect(c.logouts, 1);
  });

  testWidgets('modifiche in sospeso: avviso; "Esci comunque" esce', (t) async {
    final c = await _pressExit(t, [true]);
    expect(find.text('Modifiche non ancora salvate online'), findsOneWidget);
    expect(find.text('Riconnettiti e riprova'), findsOneWidget);
    expect(c.logouts, 0); // niente cancellato finché non si sceglie
    await t.tap(find.text('Esci comunque'));
    await t.pumpAndSettle();
    expect(c.logouts, 1);
  });

  testWidgets('"Riconnettiti e riprova": se ora è tutto online esce', (t) async {
    final c = await _pressExit(t, [true, false]);
    await t.tap(find.text('Riconnettiti e riprova'));
    await t.pumpAndSettle();
    expect(c.checks, 2);
    expect(c.logouts, 1);
  });

  testWidgets('"Riconnettiti e riprova" ancora senza rete: l\'avviso torna', (t) async {
    final c = await _pressExit(t, [true]);
    await t.tap(find.text('Riconnettiti e riprova'));
    await t.pumpAndSettle();
    expect(find.text('Modifiche non ancora salvate online'), findsOneWidget);
    expect(c.logouts, 0);
  });

  testWidgets('"Resta": non esce e non cancella niente', (t) async {
    final c = await _pressExit(t, [true]);
    await t.tap(find.text('Resta'));
    await t.pumpAndSettle();
    expect(find.text('Modifiche non ancora salvate online'), findsNothing);
    expect(c.logouts, 0);
  });
}
