// Stile della pagina pubblica /privacy in STILE ATLAS (08/12/2026), usato da
// privacy_web_page.dart. Tutto dai token del tema:
// - colori AtlasPalette scuro e chiaro (scelto dal dispositivo);
// - caratteri Cinzel (titoli, scritta ATLAS) e Alegreya (testo), gli stessi dell'app,
//   serviti dal nostro sito (nessuna richiesta a Google);
// - texture "pergamena" disegnata dal codice: rumore SVG nel colore textureInk,
//   molto trasparente (niente immagini, niente AI);
// - testo dentro una card con bordo e angoli del tema; margini da AtlasLayout.
// Se la pagina si vede male su telefono: guardare _css qui sotto.
import 'package:flutter/painting.dart';
import '../theme/atlas_layout.dart';
import '../theme/atlas_palette.dart';
import '../theme/atlas_radius.dart';
import '../theme/atlas_spacing.dart';

/// Forza della texture (opacità del rumore), come in atlas_texture.dart: più forte nel chiaro.
const double _textureDark = 0.10;
const double _textureLight = 0.15;

String _hex(Color c) {
  String two(double v) => (v * 255).round().toRadixString(16).padLeft(2, '0');
  return '#${two(c.r)}${two(c.g)}${two(c.b)}${c.a < 1 ? two(c.a) : ''}';
}

/// Rumore "pergamena" come immagine SVG nel CSS, colore e forza dal tema.
String _texture(Color ink, double alpha) {
  String n(double v) => v.toStringAsFixed(3);
  final svg = "<svg xmlns='http://www.w3.org/2000/svg' width='320' height='320'>"
      "<filter id='t'><feTurbulence type='fractalNoise' baseFrequency='.75' numOctaves='3' stitchTiles='stitch'/>"
      "<feColorMatrix values='0 0 0 0 ${n(ink.r)} 0 0 0 0 ${n(ink.g)} 0 0 0 0 ${n(ink.b)} 0 0 0 ${n(alpha * 2.2)} 0'/></filter>"
      "<rect width='100%' height='100%' filter='url(#t)'/></svg>";
  return 'url("data:image/svg+xml,${Uri.encodeComponent(svg)}")';
}

String _vars(AtlasPalette p, double tex) => '--bg:${_hex(p.background)};--bg2:${_hex(p.backgroundSecondary)};'
    '--card:${_hex(p.surface)};--text:${_hex(p.textPrimary)};--muted:${_hex(p.textSecondary)};'
    '--line:${_hex(p.border)};--link:${_hex(p.primary)};--gold:${_hex(p.gold)};'
    '--tex:${_texture(p.textureInk, tex)};';

String privacyWebCss() {
  const s = AtlasSpacing.md, l = AtlasSpacing.lg, x = AtlasSpacing.xl, sm = AtlasSpacing.sm;
  final w = AtlasLayout.listMaxWidth(AtlasLayout.tabletMinWidth).toInt(); // come le pagine (720)
  final touch = AtlasLayout.minTouchTarget.toInt();
  const fonts = '/assets/assets/fonts';
  return '@font-face{font-family:Alegreya;src:url($fonts/alegreya/Alegreya-400.ttf)}'
      '@font-face{font-family:Alegreya;font-weight:700;src:url($fonts/alegreya/Alegreya-700.ttf)}'
      '@font-face{font-family:Cinzel;src:url($fonts/cinzel/Cinzel-400.ttf)}'
      '@font-face{font-family:Cinzel;font-weight:700;src:url($fonts/cinzel/Cinzel-700.ttf)}'
      ':root{${_vars(AtlasPalette.dark, _textureDark)}}'
      '@media (prefers-color-scheme: light){:root{${_vars(AtlasPalette.light, _textureLight)}}}'
      'body{margin:0;min-height:100vh;background:var(--tex),linear-gradient(var(--bg),var(--bg2),var(--bg));'
      'background-attachment:fixed;color:var(--text);font:18px/1.6 Alegreya,Georgia,serif}'
      'main{max-width:${w}px;margin:0 auto;padding:${l}px ${s}px ${x}px}'
      'header{display:flex;align-items:center;gap:${s}px;margin:0 0 ${s}px}'
      'header img{width:56px;height:56px;border-radius:${AtlasRadius.md}px}'
      '.brand{font:700 28px Cinzel,serif;letter-spacing:5px;color:var(--text)}'
      'article{background:var(--card);border:1px solid var(--line);border-radius:${AtlasRadius.lg}px;'
      'padding:${l}px;margin:0 0 ${l}px}'
      'h1,h2{font-family:Cinzel,serif;color:var(--text)}'
      'h1{font-size:1.4em;line-height:1.3;margin:0 0 ${l}px}'
      'h2{font-size:1.05em;color:var(--gold);margin:${l}px 0 ${sm}px}'
      'p,li{color:var(--muted);margin:0 0 ${sm}px}'
      'a{color:var(--link);display:inline-block;min-height:${touch}px;line-height:${touch}px}'
      'nav{margin:0 0 ${sm}px}.app{text-align:center}'
      '@media (max-width:${AtlasLayout.tabletMinWidth.toInt()}px){article{padding:${s}px}body{font-size:17px}}';
}
