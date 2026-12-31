// SCHEDA — aiuti dei test (30/12/2026): il compendio vero, un personaggio salvato e riletto dal
// codec a partire da una bozza della creazione, e un personaggio di livello più alto costruito a
// mano. Solo voci SRD; per il caso privato le voci FINTE di creation_helpers.dart.
import 'package:atlaslantern_flutter/features/characters/domain/character.dart';
import 'package:atlaslantern_flutter/features/characters/domain/character_codec.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_catalog.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_draft.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_result.dart';
import 'package:atlaslantern_flutter/features/creation/domain/creation_view.dart';
import 'package:atlaslantern_flutter/features/settings/data/account_preferences_sync.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import '../../creation/creation_helpers.dart';
import '../page_harness.dart';

Future<CreationCatalog> srdCatalog({bool member = false}) async => CreationCatalog((await loadCompendium(member: member)).byId.values);

/// Bozza → personaggio → documento → personaggio riletto (come dal server).
Character savedFrom(CreationDraft d, CreationCatalog c, {String id = 'a'}) =>
    decodeCharacter(id, encodeCharacter(characterFromDraft(CreationView(d, c), id: id, lang: 'it')));

/// La scheda di [c] con il compendio vero ([member] = con il pacchetto privato finto).
Future<FakeCharacterRepository> pumpSheet(WidgetTester t, Character c,
    {Size size = const Size(390, 844), double text = 1, ThemeMode theme = ThemeMode.dark, bool member = false, String? tab, String? style, bool shell = false, List<Override> overrides = const []}) async {
  final repo = FakeCharacterRepository()..seed(c);
  final data = await t.runAsync(() => loadCompendium(member: member));
  await t.pumpWidget(const SizedBox()); // riparte da zero anche nella stessa prova
  await pumpCharacterApp(t, repo, initial: '/characters/${c.id}', size: size, textScale: text, theme: theme, compendium: data, style: style, shell: shell, overrides: [
    preferencesUidProvider.overrideWithValue('u1'),
    ...overrides,
  ]);
  if (tab != null) await openSheetTab(t, tab);
  return repo;
}
