// Novità di Lucien (24/12/2026, decisione del proprietario): il fumetto compare una volta
// e solo per funzioni o contenuti nuovi; le correzioni restano solo nell'elenco Novità;
// più versioni saltate = un solo fumetto con la prima riga di ciascuna.
// Se fallisce: core/changelog/news_rule.dart, changelog.dart (campo lucien), whats_new.dart.
import 'dart:io';
import 'package:atlaslantern_flutter/core/changelog/changelog.dart';
import 'package:atlaslantern_flutter/core/changelog/news_rule.dart';
import 'package:atlaslantern_flutter/core/changelog/whats_new.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

ChangelogEntry _e(String v, String line, {bool lucien = true}) =>
    ChangelogEntry(version: v, date: '2026-12-24', lucien: lucien, lines: {'it': [line, '$line bis'], 'en': [line]});

final _log = [
  _e('0.4.1', 'correzione', lucien: false),
  _e('0.4.0', 'funzione quattro'),
  _e('0.3.0', 'funzione tre'),
  _e('0.2.1', 'pulizia', lucien: false),
];

void main() {
  test('versioni: confronto numerico, il build si ignora', () {
    expect(compareVersions('0.10.0', '0.9.9'), greaterThan(0));
    expect(compareVersions('0.4.1+9', '0.4.1'), 0);
  });

  test('solo una correzione: niente fumetto', () {
    expect(newsToShow(_log, lastSeen: '0.4.0', current: '0.4.1'), isNull);
  });

  test('una versione con funzioni: quel fumetto, intero', () {
    final n = newsToShow(_log, lastSeen: '0.3.0', current: '0.4.1')!;
    expect(n.version, '0.4.0');
    expect(n.linesFor('it'), ['funzione quattro', 'funzione quattro bis']);
  });

  test('più versioni saltate: un solo fumetto con la prima riga di ciascuna', () {
    final n = newsToShow(_log, lastSeen: '0.2.0', current: '0.4.1')!;
    expect(n.version, '0.4.1');
    expect(n.linesFor('it'), ['funzione quattro', 'funzione tre']);
  });

  test('aggiornamento con sola correzione: la versione si segna vista subito', () async {
    SharedPreferences.setMockInitialValues({whatsNewStorageKey: '0.4.0'});
    final c = ProviderContainer(overrides: [
      currentVersionProvider.overrideWith((ref) async => '0.4.1'),
      changelogProvider.overrideWith((ref) async => _log),
    ]);
    addTearDown(c.dispose);
    expect(await c.read(whatsNewProvider.future), isNull);
    expect((await SharedPreferences.getInstance()).getString(whatsNewStorageKey), '0.4.1');
  });

  test('Novità vere: le versioni di correzione non hanno il fumetto', () {
    final entries = parseChangelog(File('assets/changelog/changelog.json').readAsStringSync());
    for (final e in entries) {
      if (!isFeatureVersion(e.version)) expect(e.lucien, isFalse, reason: e.version);
    }
  });
}
