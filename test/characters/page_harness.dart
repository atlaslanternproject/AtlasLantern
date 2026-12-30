// Aiuti comuni ai test delle PAGINE dei personaggi (F5.3, 22/12/2026).
// - FakeCharacterRepository: un "Firestore finto" in memoria (stesso applyFields dell'app),
//   con l'elenco dal vivo come watchAll; [failNext] fa rifiutare la prossima scrittura.
// - [style] = stile di classe, [shell] = con la barra di navigazione (30/12/2026);
// - pumpCharacterApp: l'app con il router vero delle pagine dei personaggi, il catalogo
//   VERO degli oggetti, la lingua italiana e i suggerimenti di Lucien spenti.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:atlaslantern_flutter/app/app_routes.dart';
import 'package:atlaslantern_flutter/app/character_routes.dart';
import 'package:atlaslantern_flutter/app/main_shell.dart';
import 'package:atlaslantern_flutter/compendium/data/compendium_repository.dart';
import 'package:atlaslantern_flutter/compendium/domain/compendium_pack.dart';
import 'package:atlaslantern_flutter/compendium/providers/compendium_providers.dart';
import 'package:atlaslantern_flutter/core/changelog/whats_new.dart';
import 'package:atlaslantern_flutter/core/theme/app_theme.dart';
import 'package:atlaslantern_flutter/features/characters/data/character_repository.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_codec.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_listing.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_undo.dart';
import 'package:atlaslantern_flutter/features/characters/presentation/characters_page.dart';
import 'package:atlaslantern_flutter/features/characters/providers/character_providers.dart';
import 'package:atlaslantern_flutter/features/mascot/domain/mascot_settings.dart';
import 'package:atlaslantern_flutter/features/settings/provider/language_provider.dart';
import 'package:atlaslantern_flutter/features/mascot/provider/mascot_provider.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:atlaslantern_flutter/features/auth/providers/guest_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeCharacterRepository implements CharacterRepository {
  final Map<String, Json> docs = {};
  final _changes = StreamController<void>.broadcast();
  int _next = 0;
  int writes = 0;

  /// Se non null, la prossima scrittura fallisce con questo codice.
  String? failNext;

  CharacterListing _listing() => CharacterListing(
        [for (final e in docs.entries) decodeCharacter(e.key, e.value)],
        newer: {for (final e in docs.entries) if (isNewerSchema(e.value)) e.key},
      );

  void _emit() => _changes.add(null);

  Future<void> _maybeFail() async {
    final code = failNext;
    if (code == null) return;
    failNext = null;
    throw FirebaseException(plugin: 'cloud_firestore', code: code);
  }

  /// Mette un personaggio "già sul server".
  void seed(Character c) {
    docs[c.id] = encodeCharacter(c);
    _emit();
  }

  @override
  String newId(String uid) => 'char${_next++}';

  @override
  Future<void> writeNew(String uid, Character c) async {
    writes++;
    await _maybeFail();
    docs[c.id] = encodeCharacter(c);
    _emit();
  }

  @override
  Future<bool> isOnServer(String uid, String id) async => docs.containsKey(id);

  @override
  Future<void> writeFields(String uid, String id, Map<String, Object?> fields) async {
    writes++;
    await _maybeFail();
    docs[id] = applyFields(docs[id] ?? const {}, fields);
    _emit();
  }

  @override
  Future<void> repairIfNeeded(String uid, String id, Json raw) async {}

  @override
  Stream<CharacterListing> watchAll(String uid) async* {
    yield _listing();
    yield* _changes.stream.map((_) => _listing());
  }

  @override
  Future<void> delete(String uid, String id) async {
    docs.remove(id);
    _emit();
  }

  @override
  Future<List<Json>> exportAll(String uid) async => [for (final e in docs.entries) {'id': e.key, ...e.value}];

  @override
  Future<void> deleteAll(String uid) async {
    docs.clear();
    _emit();
  }
}

/// Apre una linguetta della scheda ('scheda', 'magia', 'borsa'…; 30/12/2026).
Future<void> openSheetTab(WidgetTester t, String tab) async {
  // Con il testo molto grande su un telefono stretto le linguette scorrono con il contenuto.
  if (find.byKey(Key('sheet-tab-$tab')).evaluate().isEmpty) {
    t.state<ScrollableState>(find.descendant(of: find.byType(ListView).last, matching: find.byType(Scrollable)).first).position.jumpTo(0);
    await t.pumpAndSettle();
  }
  await t.tap(find.byKey(Key('sheet-tab-$tab')));
  await t.pumpAndSettle();
}

/// Apre il menu della scheda e tocca il comando con la chiave [key].
Future<void> openSheetMenu(WidgetTester t, String key) async {
  await t.tap(find.byKey(const Key('character-menu')));
  await t.pumpAndSettle();
  await t.tap(find.byKey(Key(key)));
  await t.pumpAndSettle();
}

/// Catalogo VERO degli oggetti (come nell'app).
CompendiumData realCatalog() => CompendiumData([
      CompendiumPack.fromJson(
          jsonDecode(File('assets/compendium/objects_srd.json').readAsStringSync()) as Map<String, Object?>),
    ]);

/// L'app con la Taverna in '/', le schede dei personaggi e il visore della Biblioteca.
Future<ProviderContainer> pumpCharacterApp(
  WidgetTester t,
  FakeCharacterRepository repo, {
  String initial = '/',
  Size size = const Size(412, 900),
  double textScale = 1,
  ThemeMode theme = ThemeMode.dark,
  Widget? home,
  List<Override> overrides = const [],
  bool tips = false,
  CompendiumData? compendium,
  String? style,
  bool shell = false,
}) async {
  SharedPreferences.setMockInitialValues({});
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final router = GoRouter(initialLocation: initial, routes: [
    GoRoute(path: '/', builder: (_, _) => home ?? const CharactersPage()),
    GoRoute(path: AppRoutes.home, builder: (_, _) => home ?? const CharactersPage()),
    if (shell) ShellRoute(builder: (c, s, child) => MainShell(location: s.uri.path, child: child), routes: characterRoutes) else ...characterRoutes,
  ]);
  addTearDown(router.dispose);
  await t.pumpWidget(ProviderScope(
    overrides: [
      characterRepositoryProvider.overrideWithValue(repo),
      currentUidProvider.overrideWithValue('u1'),
      isGuestProvider.overrideWithValue(false), // accesso fatto (ospiti: guest_library_test.dart)
      initialLanguageProvider.overrideWithValue(const Locale('it')), // numeri all'italiana (3,5)
      mascotAccountProvider.overrideWithValue('acc'),
      initialMascotProvider.overrideWithValue(MascotSettings(tips: tips, guideSeenBy: const {'acc'})),
      currentVersionProvider.overrideWith((ref) async => '0.1.0'),
      compendiumProvider.overrideWith((ref) async => compendium ?? realCatalog()),
      ...overrides,
    ],
    child: MaterialApp.router(
      routerConfig: router,
      theme: style == null ? buildAppTheme(light: true) : buildAppTheme(light: true, style: style),
      darkTheme: style == null ? buildAppTheme() : buildAppTheme(style: style),
      themeMode: theme,
      locale: const Locale('it'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (c, w) => MediaQuery(
        data: MediaQuery.of(c).copyWith(disableAnimations: true, textScaler: TextScaler.linear(textScale)),
        child: w!,
      ),
    ),
  ));
  await t.pumpAndSettle();
  return ProviderScope.containerOf(t.element(find.byType(MaterialApp)));
}
