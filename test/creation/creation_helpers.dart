// CREAZIONE GUIDATA — aiuti comuni dei test: compendio vero (SRD dagli asset) e, per chi è nel
// gruppo, un pacchetto privato FINTO fatto copiando voci SRD con codici e nomi di prova
// (nessun contenuto fuori SRD nel repository). La pagina si apre come nell'app: dentro un
// GoRouter, con la lingua italiana e il tema scelto.
import 'dart:convert';
import 'dart:io';
import 'package:atlaslantern_flutter/app/app_routes.dart';
import 'package:atlaslantern_flutter/app/character_routes.dart';
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/compendium/data/pack_store.dart';
import 'package:atlaslantern_flutter/compendium/providers/compendium_providers.dart';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/features/auth/providers/guest_provider.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_listing.dart';
import 'package:atlaslantern_flutter/features/characters/providers/character_providers.dart';
import 'package:atlaslantern_flutter/features/creation/data/creation_view_provider.dart';
import 'package:atlaslantern_flutter/features/settings/data/account_preferences_sync.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, Object?> _srd(String file, String id) =>
    ((jsonDecode(File('assets/compendium/$file').readAsStringSync()) as Map)['entries'] as List)
        .cast<Map<String, Object?>>()
        .firstWhere((e) => e['id'] == id);

/// Copia una voce SRD come voce privata di prova (solo nome inglese: "Testo in arrivo").
Map<String, Object?> fakePrivate(String file, String from, String id, String slug, {Map<String, Object?> data = const {}}) {
  final e = jsonDecode(jsonEncode(_srd(file, from))) as Map<String, Object?>;
  return {
    ...e,
    'id': id,
    'slug': slug,
    'source': 'privato',
    'status': 'approvata',
    'name': {'it': 'Prova $id', 'en': 'Test $id'},
    'aliases': {'it': [], 'en': []},
    'text': {'en': 'Test text.'},
    'data': {...(e['data'] as Map<String, Object?>), ...data},
  };
}

/// Pacchetto privato finto: una classe, una sottoclasse, un background, una specie, un incantesimo
/// e una classe senza Dado Vita (si vede ma non si sceglie).
String fakePrivatePack() => jsonEncode({
      'pack': 'prova',
      'source': 'privato',
      'version': 1,
      'entries': [
        fakePrivate('classes_srd.json', 'CLS007', 'CLS900', 'class.prova'),
        {...fakePrivate('classes_srd.json', 'CLS007', 'CLS901', 'class.rotta'), 'data': {'skills': {'count': 2, 'from': []}}},
        fakePrivate('classes_srd.json', 'SCL007', 'SCL900', 'subclass.prova', data: {'class': 'CLS900'}),
        fakePrivate('backgrounds_srd.json', 'BCK001', 'BCK900', 'background.prova'),
        fakePrivate('species_srd.json', 'SPC010', 'SPC900', 'species.prova'),
        fakePrivate('spells_srd.json', 'SPL001', 'SPL900', 'spell.prova', data: {'classes': ['wizard', 'prova']}),
      ],
    });

/// Compendio come lo vede chi ha fatto l'accesso: [member] = nella lista del gruppo.
Future<CompendiumData> loadCompendium({bool member = false}) {
  final store = MemoryPackStore();
  if (member) store.packs['${privatePackPrefix}prova'] = fakePrivatePack();
  return CompendiumRepository(loadAsset: (p) => File(p).readAsString(), store: store).load();
}

/// Apre "Ti guido io" (o la strada [start]) come nell'app, con le rotte vere.
Future<void> pumpCreation(WidgetTester t, CompendiumData data,
    {String start = AppRoutes.creationGuided, List<Override> overrides = const [], Size size = const Size(412, 2400), double text = 1, bool light = false, String? style, Map<String, Object> prefs = const {}}) async {
  SharedPreferences.setMockInitialValues(prefs);
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final router = GoRouter(initialLocation: start, routes: [
    GoRoute(path: '/', builder: (_, _) => const SizedBox()),
    GoRoute(path: AppRoutes.home, builder: (_, _) => const SizedBox()),
    ...characterRoutes,
  ]);
  addTearDown(router.dispose);
  await t.pumpWidget(const SizedBox());
  await t.pumpWidget(ProviderScope(
    overrides: [
      // Senza Firebase: chi non passa un "server finto" ha un account con l'elenco vuoto.
      if (overrides.isEmpty) characterListProvider.overrideWith((ref) => Stream.value(CharacterListing.empty)),
      isGuestProvider.overrideWithValue(false),
      ...overrides,
      preferencesUidProvider.overrideWithValue('u1'),
      compendiumProvider.overrideWith((ref) async => data),
      // Nei test non c'è Firebase: chi guarda si sa appena il compendio è caricato.
      creationReadyProvider.overrideWith((ref) => ref.watch(visibleCompendiumProvider).hasValue),
    ],
    child: MaterialApp.router(
      routerConfig: router,
      theme: style == null ? buildAppTheme(light: light) : buildAppTheme(light: light, style: style),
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

/// Tocca un elemento dopo averlo portato in vista (la lista costruisce solo quello che si vede:
/// se non c'è ancora, scorre in giù finché compare).
Future<void> tapKey(WidgetTester t, String key) async {
  final f = find.byKey(Key(key));
  final list = find.byKey(const Key('creation-list'));
  if (f.evaluate().isEmpty && list.evaluate().isNotEmpty) {
    await t.dragUntilVisible(f, list, const Offset(0, -200));
  }
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

/// "Avanti" (in fondo alla lista: prima lo porta in vista). null = spento.
Future<VoidCallback?> nextAction(WidgetTester t) async {
  final f = find.byKey(const Key('creation-next'));
  if (f.evaluate().isEmpty) await t.dragUntilVisible(f, find.byKey(const Key('creation-list')), const Offset(0, -200));
  await t.pumpAndSettle();
  return t.widget<FilledButton>(f).onPressed;
}
