// Test del menu delle impostazioni (come AmaterasuTrip) e del componente
// "Funzionalità in arrivo". Se fallisce: controllare settings_page.dart,
// settings_routes.dart, atlas_settings_card.dart e coming_soon.dart.
import 'package:atlaslantern_flutter/app/settings_routes.dart';
import 'package:atlaslantern_flutter/features/settings/presentation/pages/settings_page.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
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
  testWidgets('il menu mostra le 8 voci come Amaterasu', (tester) async {
    await _pumpSettings(tester);
    for (final title in [
      'Account',
      'Profilo',
      'Lingua',
      'Aspetto',
      'Gameplay',
      'Notifiche',
      'Dati e privacy',
      'Informazioni',
    ]) {
      expect(find.text(title), findsOneWidget, reason: title);
    }
  });

  testWidgets('Notifiche: messaggio "in arrivo" specifico', (tester) async {
    await _pumpSettings(tester);
    await tester.tap(find.text('Notifiche'));
    await tester.pump();
    expect(find.text('Le notifiche arriveranno con le campagne.'),
        findsOneWidget);
  });

  testWidgets('una card apre la sua sottopagina; le voci non pronte avvisano',
      (tester) async {
    await _pumpSettings(tester);
    await tester.tap(find.text('Gameplay'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Suoni'), 200);
    expect(find.text('Suoni'), findsOneWidget);

    // Pop-up comune: card al centro con "Ho capito", si chiude con il pulsante.
    await tester.tap(find.text('Suoni'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Funzionalità in arrivo'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    await tester.tap(find.text('Ho capito'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Funzionalità in arrivo'), findsNothing);
  });

  testWidgets('pop-up comune: si chiude anche toccando fuori', (tester) async {
    await _pumpSettings(tester);
    await tester.tap(find.text('Notifiche'));
    await tester.pumpAndSettle();
    expect(find.text('Le notifiche arriveranno con le campagne.'),
        findsOneWidget);
    await tester.tapAt(const Offset(5, 5)); // fuori dalla card
    await tester.pumpAndSettle();
    expect(find.text('Le notifiche arriveranno con le campagne.'), findsNothing);
  });
}
