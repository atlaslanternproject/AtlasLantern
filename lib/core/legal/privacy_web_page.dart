// Pagina pubblica dell'informativa privacy: https://atlaslantern.web.app/privacy
// (richiesta del 04/12/2026; serve anche a Play Console). È un file HTML statico
// (web/privacy/index.html): si legge SENZA account e senza caricare l'app.
// UNICA fonte dei testi: i file di traduzione (privacyPolicyBody IT ed EN). Il file
// HTML NON si modifica a mano: lo rigenera test/privacy_web_page_test.dart
//   PRIVACY_UPDATE=1 flutter test test/privacy_web_page_test.dart
// e lo stesso test fallisce se testi e pagina non coincidono più.
// Aspetto in stile Atlas (logo, caratteri, texture, card): privacy_web_style.dart.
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

/// Testo con righe e paragrafi → HTML. Prima riga = titolo; un blocco che inizia con
/// una riga breve senza punto finale = titoletto; righe con "•" = elenco.
String _article(PrivacyWebTexts t) {
  final blocks = t.body.split('\n\n');
  final out = StringBuffer('<article id="${t.lang}" lang="${t.lang}">\n');
  for (var i = 0; i < blocks.length; i++) {
    final lines = blocks[i].split('\n');
    if (i == 0) {
      out.writeln('<h1>${_esc(lines.first)}</h1>');
      lines.removeAt(0);
    } else if (lines.length > 1 && !lines.first.trimRight().endsWith('.')) {
      out.writeln('<h2>${_esc(lines.first)}</h2>');
      lines.removeAt(0);
    }
    var inList = false;
    for (final line in lines) {
      final item = line.startsWith('• ');
      if (item && !inList) out.writeln('<ul>');
      if (!item && inList) out.writeln('</ul>');
      inList = item;
      out.writeln(item ? '<li>${_esc(line.substring(2))}</li>' : '<p>${_esc(line)}</p>');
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
