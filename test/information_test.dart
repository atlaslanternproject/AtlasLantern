// Test di Informazioni: lettura delle Novità, regola "una volta dopo
// l'aggiornamento", email di assistenza senza dati personali.
// Se fallisce: lib/core/changelog/ e lib/features/support/support_email.dart.
import 'dart:io';
import 'package:atlaslantern_flutter/core/changelog/changelog.dart';
import 'package:atlaslantern_flutter/core/changelog/whats_new.dart';
import 'package:atlaslantern_flutter/features/support/support_email.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('le Novità si leggono, con righe per lingua', () {
    final entries =
        parseChangelog(File('assets/changelog/changelog.json').readAsStringSync());
    expect(entries, isNotEmpty);
    expect(entries.first.linesFor('it'), isNotEmpty);
    expect(entries.first.linesFor('en'), isNotEmpty);
    expect(entries.first.linesFor('fr'), entries.first.linesFor('en'),
        reason: 'lingua mancante → inglese');
  });

  test('pannello Novità: mai alla prima installazione, una volta per versione', () {
    expect(decideWhatsNew(lastSeen: null, current: '0.5.0'), isFalse);
    expect(decideWhatsNew(lastSeen: '0.4.0', current: '0.5.0'), isTrue);
    expect(decideWhatsNew(lastSeen: '0.5.0', current: '0.5.0'), isFalse);
  });

  test('email di assistenza: indirizzo giusto, oggetto e testo codificati', () {
    final uri = supportEmailUri(subject: 'Ciao & co', body: 'riga 1\nriga 2');
    expect(uri.scheme, 'mailto');
    expect(uri.path, supportEmailAddress);
    expect(uri.toString(), contains('subject=Ciao%20%26%20co'));
    expect(uri.toString(), contains('riga%201%0Ariga%202'));
  });

  test('righe tecniche: solo versione, build, lingua e piattaforma', () {
    final info =
        supportTechnicalInfo(version: '0.5.0', build: '4', languageCode: 'it');
    expect(info, startsWith('AtlasLantern 0.5.0 (4) · it · '));
    expect(info, isNot(contains('@')), reason: 'niente email');
  });
}
