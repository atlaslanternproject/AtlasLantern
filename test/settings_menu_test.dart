// Test del menu delle impostazioni (come AmaterasuTrip) e del componente
// "Funzionalità in arrivo". Se fallisce: controllare settings_page.dart,
// settings_routes.dart, atlas_settings_card.dart e coming_soon.dart.
import 'package:atlaslantern_flutter/app/settings_routes.dart';
import 'package:atlaslantern_flutter/features/settings/presentation/pages/settings_page.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:atlaslantern_flutter/features/mascot/domain/mascot_settings.dart';
import 'package:atlaslantern_flutter/features/mascot/provider/mascot_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pumpSettings(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  // Finestra alta: tutte le card visibili senza scorrere.
  tester.view.physicalSize = const Size(800, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (context, state) => const SettingsPage()),
    ...settingsRoutes,
  ]);
  await tester.pumpWidget(ProviderScope(
    // Suggerimenti di Lucien spenti: qui si prova il menu (Lucien: mascot_test.dart).
    overrides: [initialMascotProvider.overrideWithValue(const MascotSettings(tips: false))],
    child: MaterialApp.router(
      locale: const Locale('it'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('il menu mostra le 10 voci nell\'ordine deciso (03/12/2026)',
      (tester) async {
    await _pumpSettings(tester);
    const titles = [
      'Account',
      'Profilo',
      'Lingua',
      'Aspetto',
      'Accessibilità',
      'Gameplay',
      'Notifiche',
      'Dati e privacy',
      'Permessi',
      'Informazioni',
    ];
    for (final title in titles) {
      expect(find.text(title), findsOneWidget, reason: title);
    }
    // Ordine: ogni voce sta sotto la precedente.
    for (var i = 1; i < titles.length; i++) {
      expect(tester.getTopLeft(find.text(titles[i])).dy,
          greaterThan(tester.getTopLeft(find.text(titles[i - 1])).dy),
          reason: titles[i]);
    }
    expect(find.text('Ripristina impostazioni predefinite'), findsOneWidget);
  });

  testWidgets('ricerca: trova le voci anche senza accenti e apre la pagina',
      (tester) async {
    await _pumpSettings(tester);
    await tester.enterText(find.byType(TextField), 'accessibilita');
    await tester.pumpAndSettle();
    expect(find.text('Carattere per la dislessia'), findsOneWidget);
    await tester.tap(find.text('Carattere per la dislessia'));
    await tester.pumpAndSettle();
    expect(find.byType(Switch), findsNWidgets(2)); // Lexend e Alto contrasto
  });

  testWidgets('ripristina: chiede conferma e rimette i valori iniziali',
      (tester) async {
    await _pumpSettings(tester);
    // Prima si accende Lexend in Accessibilità.
    await tester.tap(find.text('Accessibilità'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(find.byType(Switch).first).value, isTrue);
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ripristina impostazioni predefinite'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ripristina'));
    await tester.pumpAndSettle();
    expect(find.text('Impostazioni ripristinate.'), findsOneWidget);
    // Ripristina rimette anche i suggerimenti di Lucien: il suo "Ho capito" è sotto il pop-up.
    expect(find.byKey(const Key('tip-ok-settings_intro')), findsOneWidget);
    await tester.tap(find.text('Ho capito').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Accessibilità'));
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(find.byType(Switch).first).value, isFalse);
  });

  testWidgets('ricerca: nessun risultato', (tester) async {
    await _pumpSettings(tester);
    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.pumpAndSettle();
    expect(find.text('Nessuna voce trovata.'), findsOneWidget);
  });

  testWidgets('Notifiche: la pagina si apre e la scelta si salva', (tester) async {
    await _pumpSettings(tester);
    await tester.tap(find.text('Notifiche'));
    await tester.pumpAndSettle();
    expect(find.text('Novità dopo un aggiornamento'), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch).first).value, isTrue);
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(find.byType(Switch).first).value, isFalse);
  });

  testWidgets('una card apre la sua sottopagina; le voci non pronte avvisano',
      (tester) async {
    await _pumpSettings(tester);
    await tester.tap(find.text('Gameplay'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Modalità principiante'), 200);
    expect(find.text('Modalità principiante'), findsOneWidget);

    // Pop-up comune: card al centro con "Ho capito", si chiude con il pulsante.
    await tester.tap(find.text('Modalità principiante'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Funzionalità in arrivo'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    await tester.tap(find.text('Ho capito'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Funzionalità in arrivo'), findsNothing);
  });

  testWidgets('pop-up comune: si chiude anche toccando fuori', (tester) async {
    await _pumpSettings(tester);
    await tester.tap(find.text('Gameplay'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Modalità principiante'), 200);
    await tester.tap(find.text('Modalità principiante'));
    await tester.pumpAndSettle();
    expect(find.text('Ho capito'), findsOneWidget);
    await tester.tapAt(const Offset(5, 5)); // fuori dalla card
    await tester.pumpAndSettle();
    expect(find.text('Ho capito'), findsNothing);
  });
}
