// Q11-5 (09/12/2026) — TEXTURE di fondo propria di ogni classe (tabella del proprietario):
// Barbaro legno bruciato, Chierico marmo, Druido corteccia, Guerriero metallo spazzolato,
// Ladro cuoio scuro, Mago pergamena runica, Monaco carta di riso, Paladino metallo lucido,
// Ranger mappa, Stregone pietra vulcanica, Warlock velluto. Il Bardo resta com'è (approvato).
// Segni FERMI, disegnati una volta sola (class_decor_layer.dart), con l'inchiostro dello
// stile molto trasparente (sceneInk: rispetta sceneStrength, quindi i controlli AAA).
// Se una texture è troppo forte: abbassare il suo numero "a" qui sotto.
import 'dart:math' as math;
import 'dart:ui';
import '../../../theme/atlas_style.dart';
import '../style_scenes/style_scene.dart';

final _dots = SceneDots(501, 260, 4);

/// Disegna la texture della classe [style] (niente per gli stili senza texture propria).
void paintClassTexture(Canvas k, Size s, String style, Color ink) {
  final w = s.width, h = s.height;
  Paint line(double a, [double width = 1]) => stroke(sceneInk(ink, a), width);
  Path wave(double y, double amp, double len, double phase) {
    final p = Path()..moveTo(0, y);
    for (var x = 8.0; x <= w + 8; x += 8) {
      p.lineTo(x, y + math.sin(x / len + phase) * amp);
    }
    return p;
  }

  switch (style) {
    case styleBarbarian: // legno bruciato: venature ondulate e nodi scuri
      for (var y = 10.0; y < h; y += 14) {
        k.drawPath(wave(y, 3, 60, y), line(.07));
      }
      for (final d in _dots.rows.take(10)) {
        k.drawOval(Rect.fromCenter(center: Offset(d[0] * w, d[1] * h), width: 18, height: 8), line(.1, 1.4));
      }
    case styleCleric: // marmo: poche venature lunghe
      for (final d in _dots.rows.take(7)) {
        final p = Path()..moveTo(d[0] * w, 0);
        for (var y = 0.0; y <= h; y += 40) {
          p.lineTo(d[0] * w + math.sin(y / 90 + d[1] * 6) * 40 + y * (d[2] - .5) * .4, y);
        }
        k.drawPath(p, line(.08, .8));
      }
    case styleDruid: // corteccia: righe verticali ondulate e spezzate
      for (var x = 6.0; x < w; x += 11) {
        for (var y = 0.0; y < h; y += 70) {
          final o = math.sin(x * 3 + y) * 4;
          k.drawLine(Offset(x + o, y), Offset(x - o, y + 52), line(.07, 1.2));
        }
      }
    case styleFighter: // metallo spazzolato: tante righe sottili orizzontali
      for (var i = 0; i < 160; i++) {
        final d = _dots.rows[i];
        final y = d[0] * h, x = d[1] * w * .6;
        k.drawLine(Offset(x, y), Offset(x + 60 + d[2] * w * .4, y), line(.03 + d[3] * .05, .7));
      }
    case styleRogue: // cuoio scuro: grana fitta a puntini
      for (final d in _dots.rows) {
        k.drawCircle(Offset(d[0] * w, d[1] * h), .6 + d[2], fill(sceneInk(ink, .05 + d[3] * .05)));
      }
    case styleWizard: // pergamena runica: fibre + piccole rune a linee
      for (var y = 18.0; y < h; y += 26) {
        k.drawPath(wave(y, 1.5, 30, y), line(.04, .6));
      }
      for (final d in _dots.rows.take(26)) {
        final c = Offset(d[0] * w, d[1] * h);
        k
          ..drawLine(c.translate(0, -6), c.translate(0, 6), line(.09))
          ..drawLine(c.translate(-4, -2 + d[2] * 6), c.translate(4, -4 + d[3] * 6), line(.09));
      }
    case styleMonk: // carta di riso: fibre lunghe in tutte le direzioni
      for (final d in _dots.rows.take(70)) {
        final c = Offset(d[0] * w, d[1] * h), a = d[2] * math.pi;
        k.drawLine(c, c + Offset(math.cos(a), math.sin(a)) * (20 + d[3] * 40), line(.05, .6));
      }
    case stylePaladin: // metallo lucido: bande di luce in diagonale
      for (var i = -2; i < 6; i++) {
        final x = i * w / 3;
        k.drawPath(
          Path()
            ..moveTo(x, 0)
            ..lineTo(x + 40, 0)
            ..lineTo(x + 40 + h * .5, h)
            ..lineTo(x + h * .5, h)
            ..close(),
          fill(sceneInk(ink, .035)),
        );
      }
    case styleRanger: // mappa: griglia leggera + curve di livello
      for (var x = 0.0; x < w; x += 48) {
        k.drawLine(Offset(x, 0), Offset(x, h), line(.04, .6));
      }
      for (var y = 0.0; y < h; y += 48) {
        k.drawLine(Offset(0, y), Offset(w, y), line(.04, .6));
      }
      for (final d in _dots.rows.take(5)) {
        for (var r = 14.0; r < 70; r += 14) {
          k.drawOval(Rect.fromCenter(center: Offset(d[0] * w, d[1] * h), width: r * 2.4, height: r * 1.6), line(.06, .8));
        }
      }
    case styleSorcerer: // pietra vulcanica: crepe + pori
      for (final d in _dots.rows.take(12)) {
        var p = Offset(d[0] * w, d[1] * h);
        final path = Path()..moveTo(p.dx, p.dy);
        for (var j = 0; j < 5; j++) {
          p += Offset(math.cos(d[2] * 6 + j) * 22, math.sin(d[3] * 6 + j * 1.7) * 22);
          path.lineTo(p.dx, p.dy);
        }
        k.drawPath(path, line(.08));
      }
      for (final d in _dots.rows.skip(12).take(90)) {
        k.drawCircle(Offset(d[0] * w, d[1] * h), .8 + d[2] * 1.4, fill(sceneInk(ink, .06)));
      }
    case styleWarlock: // velluto: puntini fitti ogni 7 px (mockup StileWarlock)
      final dot = fill(sceneInk(ink, .09));
      for (var y = 3.5; y < h; y += 7) {
        for (var x = 3.5; x < w; x += 7) {
          k.drawCircle(Offset(x, y), .9, dot);
        }
      }
  }
}
