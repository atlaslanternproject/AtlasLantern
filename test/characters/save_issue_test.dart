// F5.2 — caso 4, SALVATAGGIO RIFIUTATO: mai perso in silenzio. Dati fuori dai limiti →
// non mandati; server che rifiuta → avviso con il motivo; l'elenco resta anche
// ricaricando la pagina; "Riprova" e "Lascia stare".
// Se fallisce: character_saver.dart, save_issue_store.dart, save_issue_message.dart.
import 'package:atlaslantern_flutter/features/characters/data/character_saver.dart';
import 'package:atlaslantern_flutter/features/characters/data/save_issue_store.dart';
import 'package:atlaslantern_flutter/features/characters/domain/inventory_actions.dart';
import 'package:atlaslantern_flutter/features/characters/domain/save_issue.dart';
import 'package:atlaslantern_flutter/features/characters/presentation/save_issue_message.dart';
import 'package:atlaslantern_flutter/features/characters/providers/character_providers.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'character_helpers.dart';

void main() {
  final before = hero();
  final after = addFromCatalog(before, obj(torch), random: seeded());

  test('il server rifiuta: avviso con il motivo e il personaggio prima e dopo', () async {
    final issues = <SaveIssue>[];
    final saver = CharacterSaver(
      write: (_, _) => throw FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'),
      report: issues.add,
    );
    expect(await saver.save(before, after), isFalse);
    expect(issues.single.reason, 'permission-denied');
    expect(issues.single.after.play.items, hasLength(1));
  });

  test('dati oltre i limiti: NON mandati al server, avviso "invalid"', () async {
    var sent = 0;
    final issues = <SaveIssue>[];
    final saver = CharacterSaver(write: (_, _) async => sent++, report: issues.add);
    final tooLong = after.copyWith(base: after.base.copyWith(name: 'x' * 41));
    expect(await saver.save(before, tooLong), isFalse);
    expect(sent, 0);
    expect(issues.single.reason, startsWith(saveIssueInvalid));
  });

  test('l\'elenco degli avvisi resta sul dispositivo (anche ricaricando)', () async {
    SharedPreferences.setMockInitialValues({});
    final first = ProviderContainer();
    await first.read(saveIssuesProvider.notifier).add(
          SaveIssue(characterId: 'c1', before: before, after: after, reason: 'permission-denied', at: DateTime(2026)),
        );
    first.dispose();
    final second = ProviderContainer(); // come una pagina ricaricata
    final loaded = await second.read(saveIssuesProvider.notifier).loaded();
    expect(loaded.single.after.play.items, hasLength(1));
    second.dispose();
  });

  Future<(ProviderContainer, List<Map<String, Object?>>)> showIt(WidgetTester t, String tap) async {
    SharedPreferences.setMockInitialValues({});
    final sent = <Map<String, Object?>>[];
    final container = ProviderContainer(overrides: [
      characterSaverProvider.overrideWithValue(
        CharacterSaver(write: (_, fields) async => sent.add(fields), report: (_) {}),
      ),
    ]);
    final issue = SaveIssue(characterId: 'c1', before: before, after: after, reason: 'permission-denied', at: DateTime(2026));
    await t.runAsync(() => container.read(saveIssuesProvider.notifier).add(issue));
    await t.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: const Locale('it'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Consumer(builder: (context, ref, _) => TextButton(
          onPressed: () => showSaveIssue(context, ref, issue),
          child: const Text('apri'),
        )),
      ),
    ));
    await t.tap(find.text('apri'));
    await t.pumpAndSettle();
    expect(find.textContaining('La modifica a Prova non è stata salvata online'), findsOneWidget);
    expect(find.textContaining('il server l\'ha rifiutata'), findsOneWidget);
    await t.tap(find.text(tap));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await t.pumpAndSettle();
    return (container, sent);
  }

  testWidgets('"Lascia stare": l\'avviso si toglie', (t) async {
    final (c, sent) = await showIt(t, 'Lascia stare');
    expect(c.read(saveIssuesProvider), isEmpty);
    expect(sent, isEmpty);
  });

  testWidgets('"Riprova": si toglie e la modifica si rimanda', (t) async {
    final (c, sent) = await showIt(t, 'Riprova');
    expect(c.read(saveIssuesProvider), isEmpty);
    expect(sent.single.keys, contains(startsWith('play.items.')));
  });
}
