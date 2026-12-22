// Pagina pubblica /privacy (web/privacy/index.html): deve coincidere con i testi
// dell'informativa nei file di traduzione (IT ed EN).
// Se fallisce perché i testi sono cambiati, rigenerare la pagina con:
//   PRIVACY_UPDATE=1 flutter test test/privacy_web_page_test.dart
// (poi controllare la pagina e fare il commit). Modulo: lib/core/legal/privacy_web_page.dart.
import 'dart:io';
import 'package:atlaslantern_flutter/core/legal/privacy_web_page.dart';
import 'package:atlaslantern_flutter/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

PrivacyWebTexts _texts(String lang) {
  final l = lookupAppLocalizations(Locale(lang));
  return PrivacyWebTexts(
    lang: lang,
    languageName: l.languageName(lang),
    body: l.privacyPolicyBody,
    openApp: l.privacyWebOpenApp,
  );
}

void main() {
  final page = buildPrivacyWebPage(_texts('it'), _texts('en'));
  final file = File('web/privacy/index.html');

  test('la pagina /privacy è aggiornata con i testi dell\'informativa', () {
    if (Platform.environment['PRIVACY_UPDATE'] == '1') file.writeAsStringSync(page);
    expect(file.existsSync(), isTrue, reason: 'manca web/privacy/index.html');
    // Git su Windows può salvare il file con "a capo" CRLF: si confronta senza.
    expect(file.readAsStringSync().replaceAll('\r\n', '\n'), page,
        reason: 'testi cambiati: PRIVACY_UPDATE=1 flutter test test/privacy_web_page_test.dart');
  });

  test('struttura: due lingue, titoli, elenchi, niente HTML non sicuro', () {
    expect(page, contains('<article id="it" lang="it">'));
    expect(page, contains('<article id="en" lang="en">'));
    expect('<h1>'.allMatches(page).length, 2);
    expect(page, contains('<h2>'));
    expect(page, contains('<li>'));
    expect(page, isNot(contains('<script')));
    expect(page, contains('prefers-color-scheme: light'));
  });
}
