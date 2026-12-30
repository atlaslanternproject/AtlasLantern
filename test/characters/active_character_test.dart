// PERSONAGGIO ATTIVO sulla Mappa (31/12/2026): la barra in alto, il profilo con i numeri della scheda,
// la scelta fra più personaggi (ricordata sul dispositivo), l'invito a crearne uno.
// Se fallisce: home/presentation/home_header.dart, character_preview_page.dart, last_character_provider.dart.
import 'package:atlaslantern_flutter/features/characters/domain/character.dart';
import 'package:atlaslantern_flutter/features/characters/domain/sheet/sheet_numbers.dart';
import 'package:atlaslantern_flutter/features/characters/providers/last_character_provider.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_catalog.dart';
import 'package:atlaslantern_flutter/features/home/presentation/home_header.dart';
import 'package:atlaslantern_flutter/features/profile/providers/profile_photo_provider.dart';
import 'package:atlaslantern_flutter/features/settings/provider/account_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../creation/creation_helpers.dart';
import '../creation/ready_drafts.dart';
import 'page_harness.dart';
import 'sheet/sheet_helpers.dart';

late CreationCatalog _srd;

Character _named(String cls, String id, String name) {
  final c = savedFrom(readyDraft(cls), _srd, id: id);
  return c.copyWith(base: c.base.copyWith(name: name));
}

Future<void> _open(WidgetTester t, FakeCharacterRepository repo, {Size size = const Size(390, 844), double text = 1, ThemeMode theme = ThemeMode.dark}) async {
  final data = await t.runAsync(loadCompendium);
  await t.pumpWidget(const SizedBox());
  await pumpCharacterApp(t, repo, home: const Scaffold(body: Column(children: [HomeHeader()])), compendium: data, size: size, textScale: text, theme: theme, overrides: [
    profilePhotoUrlProvider.overrideWith((ref) async => null),
    usernameProvider.overrideWith((ref) async => 'Utente'),
  ]);
}

Future<void> _profile(WidgetTester t) async {
  await t.tap(find.byKey(const Key('home-avatar')));
  await t.pumpAndSettle();
}

void main() {
  setUpAll(() async => _srd = await srdCatalog());

  testWidgets('senza personaggi: nome utente e invito, si va alla Taverna', (t) async {
    await _open(t, FakeCharacterRepository());
    expect(find.text('Utente'), findsOneWidget);
    expect(find.text('Nessun personaggio attivo'), findsOneWidget);
    await _profile(t);
    expect(find.byKey(const Key('profile-empty')), findsOneWidget);
    expect(find.byKey(const Key('profile-tavern')), findsOneWidget);
  });

  testWidgets('un personaggio: stessi numeri della scheda, si apre la scheda', (t) async {
    final c = _named('CLS012', 'a', 'Prima');
    await _open(t, FakeCharacterRepository()..seed(c));
    final n = sheetNumbers(c, _srd);
    expect(find.text('Livello 1, PF ${n.hp!.value}'), findsOneWidget);
    await _profile(t);
    expect(find.descendant(of: find.byKey(const Key('profile-hp')), matching: find.text('${n.hp!.value}')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('profile-ac')), matching: find.text('${n.ac!.value}')), findsOneWidget);
    expect(find.text('Scegli il personaggio attivo'), findsNothing);
    await t.tap(find.byKey(const Key('profile-sheet')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('character-menu')), findsOneWidget);
  });

  testWidgets('due personaggi: la scelta cambia la Mappa e si ricorda', (t) async {
    final repo = FakeCharacterRepository()..seed(_named('CLS012', 'a', 'Prima'))..seed(_named('CLS005', 'b', 'Seconda'));
    await _open(t, repo);
    await _profile(t);
    await t.ensureVisible(find.byKey(const Key('profile-choose-b')));
    await t.tap(find.byKey(const Key('profile-choose-b')));
    await t.pumpAndSettle();
    expect(t.widget<Text>(find.byKey(const Key('profile-name'))).data, 'Seconda');
    expect((await SharedPreferences.getInstance()).getString(lastCharacterKey), 'b');
    expect(repo.writes, 0, reason: 'la scelta resta sul dispositivo');
  });

  for (final (size, text) in [(const Size(320, 640), 2.0), (const Size(390, 844), 1.0), (const Size(1440, 900), 1.0)]) {
    testWidgets('profilo senza errori: ${size.width}, testo $text', (t) async {
      for (final theme in [ThemeMode.dark, ThemeMode.light]) {
        await _open(t, FakeCharacterRepository()..seed(_named('CLS012', 'a', 'Un nome molto lungo per la prova'))..seed(_named('CLS005', 'b', 'Seconda')), size: size, text: text, theme: theme);
        expect(t.takeException(), isNull);
        await _profile(t);
        expect(t.takeException(), isNull);
      }
    });
  }
}
