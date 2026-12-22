// BIBLIOTECA PER GLI OSPITI (22/12/2026) — le pagine viste da chi non ha fatto l'accesso:
// cornice con fonte ed "Entra / Registrati", solo voci SRD approvate (anche con un indirizzo
// diretto e con la ricerca), Preferito e "Aggiungi" chiedono l'accesso, la fonte sotto la
// carta, niente "aperti di recente" salvati; telefono stretto con testo al 200%.
// Se fallisce: app/guest_shell.dart, features/auth/presentation/widgets/sign_in_prompt.dart,
// compendium/presentation/browse/entry_viewer_actions.dart.
import 'package:atlaslantern_flutter/app/app_routes.dart';
import 'package:atlaslantern_flutter/app/character_routes.dart';
import 'package:atlaslantern_flutter/app/compendium_routes.dart';
import 'package:atlaslantern_flutter/app/guest_shell.dart';
import 'package:atlaslantern_flutter/app/main_shell.dart';
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_choices.dart';
import 'package:atlaslantern_flutter/compendium/presentation/browse/entry_card.dart';
import 'package:atlaslantern_flutter/compendium/providers/compendium_choices_providers.dart';
import 'package:atlaslantern_flutter/compendium/providers/compendium_providers.dart';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/core/widgets/navigation/atlas_bottom_bar.dart';
import 'package:atlaslantern_flutter/features/auth/access/access_rules.dart';
import 'package:atlaslantern_flutter/features/auth/providers/access_provider.dart';
import 'package:atlaslantern_flutter/features/mascot/domain/mascot_settings.dart';
import 'package:atlaslantern_flutter/features/mascot/provider/mascot_provider.dart';
import 'package:atlaslantern_flutter/features/settings/data/account_preferences_sync.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'guest_private_content_test.dart' show secret, srd;

Future<ProviderContainer> _pump(WidgetTester t, String start,
    {Size size = const Size(412, 900),
    double text = 1,
    CompendiumChoices choices = const CompendiumChoices(),
    CompendiumHistory history = const CompendiumHistory(),
    bool emptyPage = false}) async {
  SharedPreferences.setMockInitialValues({});
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  // Stesse regole del router vero (router.dart): accessRedirect da ospite.
  final router = GoRouter(
    initialLocation: start,
    redirect: (_, s) => accessRedirect(AccessStatus.signedOut, s.matchedLocation),
    routes: [
      GoRoute(path: AppRoutes.login, builder: (_, _) => const Scaffold(body: Text('PAGINA DI ACCESSO'))),
      GoRoute(path: AppRoutes.register, builder: (_, _) => const Scaffold(body: Text('REGISTRAZIONE'))),
      ShellRoute(
        builder: (_, s, child) => MainShell(location: s.uri.path, child: child),
        routes: [
          if (emptyPage) GoRoute(path: '/compendium/__vuota', builder: (_, _) => const SizedBox.expand()),
          ...compendiumRoutes,
          ...characterRoutes,
        ],
      ),
    ],
  );
  addTearDown(router.dispose);
  await t.pumpWidget(ProviderScope(
    overrides: [
      accessStatusProvider.overrideWithValue(AccessStatus.signedOut),
      preferencesUidProvider.overrideWithValue(null),
      // Scelte e cronologia lette dal dispositivo all'avvio (main.dart).
      initialCompendiumChoicesProvider.overrideWithValue(choices),
      initialCompendiumHistoryProvider.overrideWithValue(history),
      mascotAccountProvider.overrideWithValue('local'),
      initialMascotProvider.overrideWithValue(const MascotSettings(tips: false, guideSeenBy: {'local'})),
      // Sul dispositivo è rimasto anche il pacchetto privato: l'ospite non deve vederlo.
      compendiumProvider.overrideWith((ref) async => CompendiumData([srd, secret])),
    ],
    child: MaterialApp.router(
      routerConfig: router,
      theme: buildAppTheme(),
      locale: const Locale('it'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (c, w) => MediaQuery(
        data: MediaQuery.of(c).copyWith(disableAnimations: true, textScaler: TextScaler.linear(text)),
        child: w!,
      ),
    ),
  ));
  await t.pumpAndSettle();
  return ProviderScope.containerOf(t.element(find.byType(MaterialApp)));
}

void main() {
  testWidgets('Biblioteca: cornice dell\'ospite, ricerca solo nei contenuti SRD approvati', (t) async {
    await _pump(t, AppRoutes.compendium);
    expect(find.byType(GuestBar), findsOneWidget);
    expect(find.byType(AtlasBottomBar), findsNothing); // personaggi, dadi, impostazioni: no
    expect(find.textContaining('SRD 5.2.1 (CC-BY-4.0)'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'Incanto del manuale');
    await t.pumpAndSettle();
    expect(find.text('Incanto del manuale'), findsOneWidget); // solo il testo scritto nel campo
    await t.enterText(find.byType(TextField), 'Nome dal manuale');
    await t.pumpAndSettle();
    expect(find.text('Dardo incantato'), findsNothing);
    await t.enterText(find.byType(TextField), 'Dardo');
    await t.pumpAndSettle();
    expect(find.text('Dardo incantato'), findsOneWidget);
  });

  testWidgets('link diretto a una categoria: niente bozze né private; Preferito chiede l\'accesso', (t) async {
    final c = await _pump(t, AppRoutes.compendiumCategory('spells'));
    expect(find.text('Dardo incantato'), findsOneWidget);
    expect(find.text('Bozza segreta'), findsNothing);
    expect(find.text('Incanto del manuale'), findsNothing);
    await t.tap(find.text('Dardo incantato'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('viewer-source')), findsOneWidget); // fonte citata
    await t.tap(find.byKey(const Key('viewer-favorite')));
    await t.pumpAndSettle();
    expect(find.text('Serve l\'accesso'), findsOneWidget);
    expect(find.textContaining('salvare i preferiti'), findsOneWidget);
    await t.tap(find.byKey(const Key('sign-in-later')));
    await t.pumpAndSettle();
    expect(c.read(compendiumChoicesProvider).favorites, isEmpty); // niente salvato
    expect(c.read(compendiumHistoryProvider).recent, isEmpty); // niente "aperti di recente"
    await t.tap(find.byKey(const Key('viewer-add')));
    await t.pumpAndSettle();
    expect(find.textContaining('aggiungere voci ai tuoi personaggi'), findsOneWidget);
    await t.tap(find.byKey(const Key('sign-in-login')));
    await t.pumpAndSettle();
    expect(find.text('PAGINA DI ACCESSO'), findsOneWidget);
  });

  testWidgets('preferiti e recenti rimasti sul dispositivo non si mostrano all\'ospite', (t) async {
    // Lasciati da un account uscito (uscita interrotta): anche il codice di una voce privata.
    const leftFav = CompendiumChoices(favorites: {'SPL001'});
    const leftHistory = CompendiumHistory(recent: ['SPL001', 'PRV001'], seen: {'SPL001': 1});
    await _pump(t, AppRoutes.compendium, choices: leftFav, history: leftHistory);
    expect(find.text('Aperti di recente'), findsNothing);
    await t.tap(find.text('Incantesimi').first);
    await t.pumpAndSettle();
    expect(find.descendant(of: find.byType(EntryCard), matching: find.byIcon(Icons.star)), findsNothing);
    await t.tap(find.text('Dardo incantato'));
    await t.pumpAndSettle();
    expect(find.descendant(of: find.byKey(const Key('viewer-favorite')), matching: find.byIcon(Icons.star_border)),
        findsOneWidget);
  });

  testWidgets('personaggi e altre pagine con un indirizzo diretto: si va all\'accesso', (t) async {
    await _pump(t, AppRoutes.character('abc'));
    expect(find.text('PAGINA DI ACCESSO'), findsOneWidget);
  });

  testWidgets('telefono stretto con testo al 200%: barra dell\'ospite senza pezzi fuori e pulsanti da 48', (t) async {
    // Solo la cornice nuova su una pagina vuota: la pagina della Biblioteca (modulo approvato,
    // NON di questa tappa) al 200% su 320 px esce già dallo schermo da sola (intestazione e
    // riquadri): problema segnalato a parte (DA-CONFERMARE n. 40).
    await _pump(t, '/compendium/__vuota', size: const Size(320, 700), text: 2, emptyPage: true);
    expect(t.takeException(), isNull);
    expect(t.getSize(find.byType(GuestBar)).height, lessThan(160));
    await expectLater(t, meetsGuideline(androidTapTargetGuideline));
    await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    expect(find.byKey(const Key('guest-register')), findsNothing); // barra corta: un solo pulsante
    await t.tap(find.byKey(const Key('guest-join')));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull); // anche il pop-up ci sta
    await expectLater(t, meetsGuideline(androidTapTargetGuideline));
    await t.ensureVisible(find.byKey(const Key('sign-in-register'))); // nel pop-up si scorre
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('sign-in-register')));
    await t.pumpAndSettle();
    expect(find.text('REGISTRAZIONE'), findsOneWidget);
  });

  testWidgets('telefono normale: la barra dice la fonte e ha Registrati ed Entra', (t) async {
    await _pump(t, AppRoutes.compendium);
    await t.tap(find.byKey(const Key('guest-register')));
    await t.pumpAndSettle();
    expect(find.text('REGISTRAZIONE'), findsOneWidget);
  });
}
