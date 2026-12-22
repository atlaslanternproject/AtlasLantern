// DA-CONFERMARE n. 40 (23/12/2026) — Biblioteca con il testo al 200% su un telefono stretto
// (320 px): niente esce dallo schermo (intestazione, ricerca, riquadri, categorie, carta
// aperta), aree da 48 px con un nome. Con il testo normale l'aspetto resta IDENTICO:
// intestazione fissa, 3 colonne al telefono, riquadri della misura di sempre (320, 360,
// 412 px, computer). Caratteri VERI dell'app (Alegreya, Cinzel, Lexend), non quello di
// prova dei test (più largo): le misure sono quelle del telefono.
// Se fallisce: compendium_home_page.dart (scrollsWithBody), library_grid.dart
// (libraryTileLayout), core/widgets/layout/atlas_fixed_header_page.dart.
import 'dart:convert';
import 'dart:io';

import 'package:atlaslantern_flutter/app/app_routes.dart';
import 'package:atlaslantern_flutter/app/compendium_routes.dart';
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_pack.dart';
import 'package:atlaslantern_flutter/compendium/presentation/browse/category_tile.dart';
import 'package:atlaslantern_flutter/compendium/presentation/browse/entry_card.dart';
import 'package:atlaslantern_flutter/compendium/presentation/browse/library_grid.dart';
import 'package:atlaslantern_flutter/compendium/providers/compendium_providers.dart';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/core/theme/atlas_layout.dart';
import 'package:atlaslantern_flutter/features/auth/providers/guest_provider.dart';
import 'package:atlaslantern_flutter/features/mascot/domain/mascot_settings.dart';
import 'package:atlaslantern_flutter/features/mascot/provider/mascot_provider.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _title = 'Biblioteca · Compendio delle regole 2024';

CompendiumData _catalog() => CompendiumData([
      for (final n in bundledPacks)
        CompendiumPack.fromJson(
            jsonDecode(File('assets/compendium/${n}_srd.json').readAsStringSync()) as Map<String, Object?>),
    ]);

Future<void> _pump(WidgetTester t, String start, Size size, double text, {bool light = false}) async {
  SharedPreferences.setMockInitialValues({});
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final router = GoRouter(initialLocation: start, routes: compendiumRoutes);
  addTearDown(router.dispose);
  await t.pumpWidget(ProviderScope(
    overrides: [
      isGuestProvider.overrideWithValue(false), // la pagina è la stessa anche per gli ospiti
      mascotAccountProvider.overrideWithValue('acc'),
      initialMascotProvider.overrideWithValue(const MascotSettings(tips: false, guideSeenBy: {'acc'})),
      compendiumProvider.overrideWith((ref) async => _catalog()),
    ],
    child: MaterialApp.router(
      routerConfig: router,
      theme: buildAppTheme(light: light),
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
}

Future<void> _checkScreen(WidgetTester t) async {
  expect(t.takeException(), isNull); // nessun "overflow"
  await expectLater(t, meetsGuideline(androidTapTargetGuideline));
  await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
}

/// Scorre tutta la pagina dall'alto in basso controllando ogni pezzo di schermo.
Future<void> _checkWholePage(WidgetTester t) async {
  final pos = t.state<ScrollableState>(find.byType(Scrollable).first).position;
  while (true) {
    await _checkScreen(t);
    if (pos.pixels >= pos.maxScrollExtent) break;
    pos.jumpTo((pos.pixels + pos.viewportDimension * 0.8).clamp(0, pos.maxScrollExtent));
    await t.pumpAndSettle();
  }
}

bool _headerScrolls(WidgetTester t) =>
    find.ancestor(of: find.text(_title), matching: find.byType(Scrollable)).evaluate().isNotEmpty;

Future<void> _font(String family, List<String> files) async {
  final l = FontLoader(family);
  for (final f in files) {
    l.addFont(rootBundle.load(f));
  }
  await l.load();
}

void main() {
  const narrow = Size(320, 700);
  setUpAll(() async {
    const a = 'assets/fonts/alegreya/Alegreya';
    await _font('Alegreya', ['$a-400.ttf', '$a-500.ttf', '$a-600.ttf', '$a-700.ttf']);
    await _font('Cinzel', ['assets/fonts/cinzel/Cinzel-400.ttf', 'assets/fonts/cinzel/Cinzel-700.ttf']);
    await _font('Lexend', ['assets/fonts/lexend/Lexend-400.ttf']);
  });

  for (final light in [false, true]) {
    testWidgets('320 px, testo 200% (${light ? 'chiaro' : 'scuro'}): la Biblioteca sta tutta nello schermo',
        (t) async {
      final semantics = t.ensureSemantics();
      await _pump(t, AppRoutes.compendium, narrow, 2, light: light);
      expect(_headerScrolls(t), isTrue); // titolo e ricerca scorrono con i riquadri
      await _checkWholePage(t);
      expect(find.byKey(const Key('category-rules')), findsOneWidget); // arrivati all'ultimo riquadro
      semantics.dispose();
    });
  }

  testWidgets('320 px, testo 200%: ricerca, categorie e carta aperta senza pezzi fuori', (t) async {
    await _pump(t, AppRoutes.compendium, narrow, 2);
    await t.enterText(find.byType(TextField), 'fuoco');
    await t.pumpAndSettle();
    await _checkScreen(t);
    for (final c in ['spells', 'items', 'conditions', 'rules']) {
      await _pump(t, AppRoutes.compendiumCategory(c), narrow, 2);
      await _checkScreen(t);
    }
    await t.tap(find.byType(EntryCard).first);
    await t.pumpAndSettle();
    await _checkScreen(t);
  });

  testWidgets('telefono 320, testo normale: intestazione fissa, niente esce dallo schermo', (t) async {
    await _pump(t, AppRoutes.compendium, narrow, 1);
    expect(_headerScrolls(t), isFalse);
    await _checkWholePage(t);
  });

  for (final (name, size) in [('telefono 320', narrow), ('telefono 360', Size(360, 780)), ('telefono 412', Size(412, 900)), ('computer', Size(1280, 800))]) {
    testWidgets('$name, testo normale: aspetto di sempre', (t) async {
      await _pump(t, AppRoutes.compendium, size, 1);
      await _checkScreen(t);
      expect(_headerScrolls(t), isFalse); // intestazione fissa
      final available = t.getSize(find.byType(LibraryGrid)).width;
      final grid = AtlasLayout.libraryGrid(available, screenWidth: size.width, gap: libraryGap);
      final phone = AtlasLayout.formFactor(size.width) == AtlasFormFactor.phone;
      final tile = t.getSize(find.byType(CategoryTile).first);
      expect(tile.width, moreOrLessEquals(grid.tile, epsilon: 0.01));
      expect(tile.height, moreOrLessEquals(grid.tile * (phone ? 1.07 : 1), epsilon: 0.01));
      if (phone) expect(grid.columns, 3);
    });
  }
}
