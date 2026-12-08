// Pagina pubblica dell'informativa privacy: https://atlaslantern.web.app/privacy
// (richiesta del 04/12/2026; serve anche a Play Console). È un file HTML statico
// (web/privacy/index.html): si legge SENZA account e senza caricare l'app.
// UNICA fonte dei testi: i file di traduzione (privacyPolicyBody IT ed EN). Il file
// HTML NON si modifica a mano: lo rigenera test/privacy_web_page_test.dart
//   PRIVACY_UPDATE=1 flutter test test/privacy_web_page_test.dart
// e lo stesso test fallisce se testi e pagina non coincidono più.
// Aspetto in stile Atlas (logo, caratteri, texture, card): privacy_web_style.dart.
import 'legal_sections.dart';
import 'privacy_web_style.dart';

/// Testi di una lingua (dai file di traduzione).
class PrivacyWebTexts {
  const PrivacyWebTexts({
    required this.lang,
    required this.languageName,
    required this.body,
    required this.openApp,
  });
  final String lang;
  final String languageName;
  final String body;
  final String openApp;
}

/// Nome del marchio nell'intestazione (come la scritta del logo nell'app).
const String brandName = 'ATLAS';

String buildPrivacyWebPage(PrivacyWebTexts it, PrivacyWebTexts en) {
  final title = _esc(it.body.split('\n').first);
  return '''<!DOCTYPE html>
<html lang="it">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>$title</title>
<meta name="description" content="${_esc(en.body.split('\n').first)}">
<link rel="icon" href="/favicon.png">
<style>${privacyWebCss()}</style>
</head>
<body>
<main>
<header><img src="/icons/Icon-192.png" alt=""><span class="brand">${_esc(brandName)}</span></header>
<nav><a href="#it" lang="it">${_esc(it.languageName)}</a> · <a href="#en" lang="en">${_esc(en.languageName)}</a></nav>
${_article(it)}
${_article(en)}
<p class="app"><a href="/">${_esc(it.openApp)}</a> · <a href="/" lang="en">${_esc(en.openApp)}</a></p>
</main>
</body>
</html>
''';
}

/// Testo → HTML, con la stessa divisione in sezioni della pagina nell'app
/// (legal_sections.dart).
String _article(PrivacyWebTexts t) {
  final doc = parseLegalText(t.body);
  final out = StringBuffer('<article id="${t.lang}" lang="${t.lang}">\n');
  out.writeln('<h1>${_esc(doc.title)}</h1>');
  for (final s in doc.sections) {
    if (s.heading != null) out.writeln('<h2>${_esc(s.heading!)}</h2>');
    var inList = false;
    for (final line in s.lines) {
      if (line.bullet && !inList) out.writeln('<ul>');
      if (!line.bullet && inList) out.writeln('</ul>');
      inList = line.bullet;
      out.writeln(line.bullet ? '<li>${_esc(line.text)}</li>' : '<p>${_esc(line.text)}</p>');
    }
    if (inList) out.writeln('</ul>');
  }
  out.write('</article>');
  return out.toString();
}

String _esc(String s) => s
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');

/// Indirizzo della pagina pubblica (pulsante "Apri la versione pubblica" nell'app).
const String privacyPublicUrl = 'https://atlaslantern.web.app/privacy';
