// Correzioni del 09/12/2026 (prove del proprietario): nomi dei luoghi nella barra con
// il nome completo per i lettori di schermo, titoli uguali alla barra, Biblioteca sul
// computer (centrata, riquadri da 180, titolo allineato) e riscontro di mouse e Tab
// (AtlasHover). Se fallisce: atlas_nav_destinations.dart, library_grid.dart,
// atlas_layout.dart (libraryGrid) o atlas_hover.dart.
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/compendium/presentation/browse/category_tile.dart';
import 'package:atlaslantern_flutter/compendium/presentation/browse/compendium_home_page.dart';
import 'package:atlaslantern_flutter/compendium/providers/compendium_providers.dart';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/core/theme/atlas_layout.dart';
import 'package:atlaslantern_flutter/core/widgets/common/atlas_hover.dart';
import 'package:atlaslantern_flutter/core/widgets/navigation/atlas_navigation.dart';
import 'package:atlaslantern_flutter/features/settings/presentation/pages/settings_page.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pump(WidgetTester t, Widget home, {double width = 1440}) async {
  SharedPreferences.setMockInitialValues({});
  t.view.physicalSize = Size(width, 900);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(ProviderScope(
    overrides: [compendiumProvider.overrideWith((ref) async => CompendiumData(const []))],
    child: MaterialApp(
      theme: appTheme,
      locale: const Locale('it'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    ),
  ));
  await t.pumpAndSettle();
}

void main() {
  testWidgets('barra: i cinque luoghi, e il lettore di schermo legge anche la funzione', (t) async {
    await _pump(t, AtlasNavigation(currentIndex: 0, onTap: (_) {}, child: const SizedBox()));
    for (final name in ['Mappa', 'Taverna', 'Tavolo', 'Biblioteca', 'Torre']) {
      expect(find.text(name), findsOneWidget, reason: name);
    }
    for (final spoken in ['Taverna, Personaggi', 'Tavolo, Campagne', 'Biblioteca, Compendio delle regole 2024', 'Torre, Impostazioni']) {
      expect(find.bySemanticsLabel(spoken), findsOneWidget, reason: spoken);
    }
  });

  testWidgets('titoli = nome della barra · funzione', (t) async {
    await _pump(t, const SettingsPage());
    expect(find.text('Torre · Impostazioni'), findsOneWidget);
    await _pump(t, const CompendiumHomePage());
    expect(find.text('Biblioteca · Compendio delle regole 2024'), findsOneWidget);
  });

  test('griglia della Biblioteca: riquadri da 180 sul computer, 3 colonne al telefono', () {
    final pc = AtlasLayout.libraryGrid(1240, screenWidth: 1440, gap: 12);
    expect(pc.tile, 180);
    expect(pc.width, lessThanOrEqualTo(AtlasLayout.libraryMaxWidth));
    expect(pc.columns, 5); // (1100 + 12) / 192 = 5,8
    final phone = AtlasLayout.libraryGrid(412, screenWidth: 412, gap: 12);
    expect(phone.columns, 3);
  });

  testWidgets('Biblioteca sul computer: griglia centrata e allineata a titolo e ricerca', (t) async {
    await _pump(t, const CompendiumHomePage());
    final tiles = find.byType(CategoryTile);
    final first = t.getRect(tiles.first);
    expect(first.width, closeTo(180, 0.5));
    final title = t.getTopLeft(find.text('Biblioteca · Compendio delle regole 2024'));
    final search = t.getRect(find.byType(TextField));
    expect(title.dx, closeTo(first.left, 1), reason: 'titolo allineato alla griglia');
    expect(search.left, closeTo(first.left, 1), reason: 'ricerca allineata alla griglia');
    var right = 0.0;
    for (final e in tiles.evaluate()) {
      right = right > t.getRect(find.byWidget(e.widget)).right ? right : t.getRect(find.byWidget(e.widget)).right;
    }
    expect(first.left - 0, closeTo(1440 - right, 1), reason: 'centrata');
  });

  testWidgets('AtlasHover: mano e ingrandimento col mouse, contorno con Tab', (t) async {
    await _pump(t, Scaffold(
      body: Center(
        child: AtlasHover(child: InkWell(onTap: () {}, child: const SizedBox(width: 100, height: 100))),
      ),
    ));
    expect(t.widget<AnimatedScale>(find.byType(AnimatedScale)).scale, 1);
    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(t.getCenter(find.byType(InkWell)));
    await t.pumpAndSettle();
    expect(t.widget<AnimatedScale>(find.byType(AnimatedScale)).scale, AtlasHoverStyle.scale);
    final region = find.descendant(of: find.byType(AtlasHover), matching: find.byType(MouseRegion)).first;
    expect(t.widget<MouseRegion>(region).cursor, SystemMouseCursors.click);
    await mouse.moveTo(Offset.zero);
    await t.pumpAndSettle();
    expect(find.byType(Positioned), findsNothing);
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pumpAndSettle();
    expect(find.descendant(of: find.byType(AtlasHover), matching: find.byType(Positioned)), findsOneWidget);
  });
}
