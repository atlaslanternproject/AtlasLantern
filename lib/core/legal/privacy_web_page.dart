// Pagina pubblica dell'informativa privacy: https://atlaslantern.web.app/privacy
// (richiesta del 04/12/2026; serve anche a Play Console). È un file HTML statico
// (web/privacy/index.html): si legge SENZA account e senza caricare l'app.
// UNICA fonte dei testi: i file di traduzione (privacyPolicyBody IT ed EN). Il file
// HTML NON si modifica a mano: lo rigenera test/privacy_web_page_test.dart
//   PRIVACY_UPDATE=1 flutter test test/privacy_web_page_test.dart
// e lo stesso test fallisce se testi e pagina non coincidono più.
// Colori dai token del tema (AtlasPalette scuro e chiaro, scelto dal dispositivo),
// misure da AtlasSpacing/AtlasLayout. Se la pagina si vede male: _css qui sotto.
import 'package:flutter/painting.dart';
import '../theme/atlas_layout.dart';
import '../theme/atlas_palette.dart';
import '../theme/atlas_spacing.dart';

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

String buildPrivacyWebPage(PrivacyWebTexts it, PrivacyWebTexts en) {
  final title = _esc(it.body.split('\n').first);
  return '''<!DOCTYPE html>
<html lang="it">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>$title</title>
<meta name="description" content="${_esc(en.body.split('\n').first)}">
<style>${_css()}</style>
</head>
<body>
<main>
<nav><a href="#it" lang="it">${_esc(it.languageName)}</a> · <a href="#en" lang="en">${_esc(en.languageName)}</a></nav>
${_article(it)}
<hr>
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

String _hex(Color c) {
  String two(double v) => (v * 255).round().toRadixString(16).padLeft(2, '0');
  return '#${two(c.r)}${two(c.g)}${two(c.b)}${c.a < 1 ? two(c.a) : ''}';
}

String _vars(AtlasPalette p) => '--bg:${_hex(p.background)};--bg2:${_hex(p.backgroundSecondary)};'
    '--text:${_hex(p.textPrimary)};--muted:${_hex(p.textSecondary)};'
    '--line:${_hex(p.border)};--link:${_hex(p.primary)};';

String _css() {
  const s = AtlasSpacing.md, l = AtlasSpacing.lg, x = AtlasSpacing.xl;
  final w = AtlasLayout.listMaxWidth(AtlasLayout.tabletMinWidth); // come le pagine (720)
  return '@font-face{font-family:Alegreya;src:url(/assets/assets/fonts/alegreya/Alegreya-400.ttf)}'
      ':root{${_vars(AtlasPalette.dark)}}'
      '@media (prefers-color-scheme: light){:root{${_vars(AtlasPalette.light)}}}'
      'body{margin:0;background:linear-gradient(var(--bg),var(--bg2),var(--bg));'
      'color:var(--text);font:18px/1.6 Alegreya,Georgia,serif}'
      'main{max-width:${w.toInt()}px;margin:0 auto;padding:${x}px ${s}px}'
      'h1{font-size:1.6em;line-height:1.25;margin:0 0 ${l}px}'
      'h2{font-size:1.15em;margin:${l}px 0 ${AtlasSpacing.sm}px}'
      'p,li{color:var(--muted);margin:0 0 ${AtlasSpacing.sm}px}'
      'hr{border:0;border-top:1px solid var(--line);margin:${x}px 0}'
      'a{color:var(--link);display:inline-block;min-height:${AtlasLayout.minTouchTarget.toInt()}px;'
      'line-height:${AtlasLayout.minTouchTarget.toInt()}px}'
      'nav{margin-bottom:${s}px}.app{margin-top:${x}px}';
}
