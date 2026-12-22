// Home a mappa (Q11-4): i luoghi (quattro dal 09/12/2026) sono pulsanti con il nome per i lettori di
// schermo e aprono la loro voce; "Home a elenco" mostra le card; "Continua" riapre
// l'ultima pagina; al 200 % le etichette non escono dallo schermo e non si coprono;
// la tavola si adatta allo spazio; ogni classe ha il suo simbolo.
import 'dart:ui' as ui;
import 'package:atlaslantern_flutter/app/main_shell.dart';
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/compendium/providers/compendium_providers.dart';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/core/theme/atlas_style.dart';
import 'package:atlaslantern_flutter/core/widgets/class_symbols/class_symbol.dart';
import 'package:atlaslantern_flutter/features/home/domain/home_place.dart';
import 'package:atlaslantern_flutter/features/home/presentation/continue_target.dart';
import 'package:atlaslantern_flutter/features/home/presentation/home_dashboard.dart';
import 'package:atlaslantern_flutter/features/home/presentation/map/home_map.dart';
import 'package:atlaslantern_flutter/features/home/presentation/map/home_map_layout.dart';
import 'package:atlaslantern_flutter/features/home/provider/last_page_provider.dart';
import 'package:atlaslantern_flutter/features/profile/providers/profile_photo_provider.dart';
import 'package:atlaslantern_flutter/features/settings/domain/appearance_settings.dart';
import 'package:atlaslantern_flutter/features/settings/provider/account_provider.dart';
import 'package:atlaslantern_flutter/features/settings/provider/appearance_provider.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations_it.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _pump(
  WidgetTester t, {
  Size size = const Size(412, 892),
  double text = 1,
  bool list = false,
  String? last,
}) async {
  SharedPreferences.setMockInitialValues({});
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        profilePhotoUrlProvider.overrideWith((ref) async => null),
        usernameProvider.overrideWith((ref) async => 'Prova'),
        compendiumProvider.overrideWith(
          (ref) async => CompendiumData(const []),
        ),
        initialAppearanceProvider.overrideWithValue(
          AppearanceSettings(homeList: list),
        ),
        initialLastPageProvider.overrideWithValue(last),
      ],
      child: MaterialApp(
        theme: buildAppTheme(),
        locale: const Locale('it'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(text)),
          child: child!,
        ),
        home: const Scaffold(body: HomeDashboard()),
      ),
    ),
  );
  await t.pumpAndSettle();
  return ProviderScope.containerOf(t.element(find.byType(HomeDashboard)));
}

void main() {
  testWidgets('cinque luoghi con il nome; la Biblioteca apre il Compendio', (
    t,
  ) async {
    final c = await _pump(t);
    c.listen(
      navIndexProvider,
      (_, _) {},
    ); // come la cornice comune, che la tiene viva
    expect(find.byType(HomeMap), findsOneWidget);
    for (final p in HomePlace.values) {
      expect(find.byKey(Key('place-${p.name}')), findsOneWidget);
    }
    expect(find.bySemanticsLabel('Biblioteca: apri Compendio'), findsOneWidget);
    await t.tap(find.byKey(const Key('place-library')));
    await t.pumpAndSettle();
    expect(c.read(navIndexProvider), 3);
  });

  testWidgets('Home a elenco: le stesse cinque voci in card, senza mappa', (
    t,
  ) async {
    final c = await _pump(t, list: true);
    c.listen(navIndexProvider, (_, _) {});
    expect(find.byType(HomeMap), findsNothing);
    await t.tap(find.byKey(const Key('place-list-tower')));
    await t.pumpAndSettle();
    expect(c.read(navIndexProvider), 4);
  });

  testWidgets('Continua mostra l\'ultima pagina aperta', (t) async {
    await _pump(t, last: '/compendium/spells');
    expect(find.text('Incantesimi'), findsOneWidget);
  });

  test('pagine da ricordare e nomi di Continua', () {
    final l = AppLocalizationsIt();
    expect(rememberPage('/home'), isFalse);
    expect(rememberPage('/'), isFalse);
    expect(rememberPage('/settings/appearance'), isTrue);
    expect(continueLabel(l, '/settings/appearance').$1, 'Aspetto');
    expect(continueLabel(l, 'tab:3'), ('Compendio delle regole 2024', 'Biblioteca'));
  });

  for (final (name, size) in [
    ('telefono', Size(412, 892)),
    ('piccolo', Size(320, 640)),
    ('computer', Size(1440, 900)),
  ]) {
    testWidgets(
      'testo al 200 % su $name: etichette dentro lo schermo e senza sovrapposizioni',
      (t) async {
        await _pump(t, size: size, text: 2);
        // Con il testo grande la pagina scorre: si va fino in fondo alla mappa.
        await t.drag(find.byType(CustomScrollView), const Offset(0, -2000));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
        final map = t.getRect(find.byType(HomeMap));
        final rects = [
          for (final p in HomePlace.values)
            t.getRect(find.byKey(Key('place-${p.name}'))),
        ];
        for (var i = 0; i < rects.length; i++) {
          expect(
            rects[i].left >= map.left - 0.5 &&
                rects[i].right <= map.right + 0.5,
            isTrue,
            reason: '$i fuori',
          );
          expect(rects[i].height >= 48, isTrue);
          for (var j = i + 1; j < rects.length; j++) {
            expect(
              rects[i].overlaps(rects[j]),
              isFalse,
              reason: '$i e $j si coprono',
            );
          }
        }
      },
    );
  }

  test('la tavola si adatta allo spazio, senza ingrandirsi troppo', () {
    final phone = HomeMapFit(const Size(412, 600));
    expect(phone.scale, closeTo(412 / 390, 0.001)); // decide la larghezza
    expect(HomeMapFit(const Size(2000, 2000)).scale, 2.4);
    final at = phone.placeAt(HomePlace.tavern);
    expect(at.dx > 0 && at.dx < 412 && at.dy > 0 && at.dy < 600, isTrue);
  });

  test('ogni classe ha il suo simbolo; Pietra, Pergamena e Nessuno no', () {
    for (final s in atlasStyles) {
      expect(classSymbolOf(s.id) != null, s.isClass, reason: s.id);
      final rec = ui.PictureRecorder();
      paintClassSymbol(
        Canvas(rec),
        s.id,
        const Offset(50, 50),
        40,
        12345,
        const Color(0xFFFFFFFF),
      );
      rec.endRecording();
    }
  });

  test('correzioni 09/12: quattro luoghi a rombo, niente Fucina', () {
    expect(HomePlace.values.length, 4);
    final c = (HomePlace.library.at + HomePlace.table.at) / 2;
    expect(HomePlace.tower.at.dx, c.dx); // Torre in alto al centro
    expect(HomePlace.tavern.at.dx, c.dx); // Taverna in basso al centro
    expect(HomePlace.library.at.dy, HomePlace.table.at.dy); // ai lati, alla stessa altezza
    expect(c.dx - HomePlace.library.at.dx, HomePlace.table.at.dx - c.dx);
    expect(HomePlace.tower.at.dy < c.dy && HomePlace.tavern.at.dy > c.dy, isTrue);
  });

  testWidgets('computer: barra e card in alto larghe al massimo come gli elenchi, centrate', (t) async {
    await _pump(t, size: const Size(1440, 900));
    final card = t.getRect(find.byKey(const Key('home-next-session')));
    expect(card.left, greaterThanOrEqualTo((1440 - 840) / 2 - 1));
    expect(card.width, greaterThan(400), reason: 'card larghe metà riga, non strette sul testo');
    final map = t.getRect(find.byType(HomeMap));
    final tower = t.getRect(find.byKey(const Key('place-tower')));
    expect(tower.center.dx, closeTo(map.center.dx, 1), reason: 'mappa centrata');
  });
}
