// Scene delle classi, gruppo 2 (08/12/2026), dall'anteprima approvata, in funzione del
// tempo (gli eventi "a caso" usano un seme per ogni ciclo: sempre uguali, mai accumulati):
// - Guerriero: righe d'acciaio in diagonale, un riflesso che passa, scintille ogni tanto;
// - Ladro: fumo che scorre piano + un luccichio di lama ogni qualche secondo;
// - Mago: cerchio magico che gira + rune che salgono (disegnate a linee: niente
//   caratteri speciali, che sul sito farebbero scaricare un font da Google);
// - Monaco: onde di calma che si allargano dal centro + respiro di luce.
// Colori in più (scintille, riflesso): AtlasStyle.extra.
import 'dart:math' as math;
import 'dart:ui';
import 'style_scene.dart';

class FighterScene extends StyleScene {
  FighterScene();
  static const _burstEvery = 1550.0, _burstLife = 830.0;

  @override
  void paint(Canvas canvas, Size size, double t, Color ink, bool light, List<Color> extra) {
    final w = size.width, h = size.height;
    final line = stroke(sceneInk(ink, light ? 0.25 : 0.12), 1);
    for (var x = -h; x < w; x += 22) {
      canvas.drawLine(Offset(x, 0), Offset(x + h, h), line);
    }
    final sx = (t / 14) % (w + 300) - 150;
    canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..shader = Gradient.linear(Offset(sx - 60, 0), Offset(sx + 60, 0),
              [sceneInk(ink, 0), sceneInk(ink, light ? 0.35 : 0.22), sceneInk(ink, 0)], [0, 0.5, 1]));
    // Scintille: una raffica per ciclo, che cade con la gravità e si spegne.
    final n = (t / _burstEvery).floor();
    final age = t - n * _burstEvery;
    if (age > _burstLife || extra.isEmpty) return;
    final r = math.Random(n);
    final origin = Offset(lerpRange(w * 0.2, w * 0.8, r.nextDouble()), h * 0.85);
    final f = age * 60 / 1000; // fotogrammi dell'anteprima
    final spark = fill(sceneInk(extra.first, math.max(0, 1 - 0.02 * f)));
    for (var i = 0; i < 18; i++) {
      final vx = lerpRange(-2.5, 2.5, r.nextDouble()), vy = lerpRange(-4, -1, r.nextDouble());
      canvas.drawRect(Rect.fromLTWH(origin.dx + vx * f, origin.dy + vy * f + 0.06 * f * f, 2, 2), spark);
    }
  }
}

class RogueScene extends StyleScene {
  RogueScene();
  final _smoke = SceneDots(31, 10, 4); // x, y, raggio, velocità
  static const _glintEvery = 3500.0, _glintLife = 600.0;

  @override
  void paint(Canvas canvas, Size size, double t, Color ink, bool light, List<Color> extra) {
    final w = size.width, h = size.height;
    for (final m in _smoke.rows) {
      final radius = lerpRange(40, 90, m[2]);
      final v = lerpRange(6, 18, m[3]);
      final x = frac(m[0] + v * t / 1000 / (w + 2 * radius)) * (w + 2 * radius) - radius;
      final c = Offset(x, lerpRange(h * 0.4, h, m[1]));
      canvas.drawCircle(
          c,
          radius,
          Paint()
            ..shader = Gradient.radial(c, radius, [sceneInk(ink, light ? 0.22 : 0.16), sceneInk(ink, 0)]));
    }
    final n = (t / _glintEvery).floor();
    final k = (t - n * _glintEvery) / _glintLife;
    if (k >= 1 || extra.isEmpty) return;
    final r = math.Random(n);
    final glint = stroke(sceneInk(extra.first, 0.8 * (1 - (k * 2 - 1).abs())), 2);
    canvas.save();
    canvas.translate(lerpRange(w * 0.2, w * 0.8, r.nextDouble()), lerpRange(h * 0.15, h * 0.5, r.nextDouble()));
    canvas.rotate(-0.7);
    canvas.drawLine(const Offset(-30, 0), const Offset(30, 0), glint);
    canvas.drawCircle(Offset(30 * (k * 2 - 1), 0), 3, glint);
    canvas.restore();
  }
}

/// Rune semplici disegnate a linee (punti in una cella 0..1 × 0..1, a coppie).
const List<List<double>> _runes = [
  [0.3, 0, 0.3, 1, 0.3, 0.2, 0.8, 0, 0.3, 0.45, 0.8, 0.25], // ᚠ
  [0.3, 0, 0.3, 1, 0.3, 0, 0.8, 0.3, 0.8, 0.3, 0.8, 1], // ᚢ
  [0.3, 0, 0.3, 1, 0.3, 0.25, 0.75, 0.5, 0.75, 0.5, 0.3, 0.75], // ᚦ
  [0.5, 0, 0.5, 1, 0.5, 0.35, 0.1, 0.1, 0.5, 0.35, 0.9, 0.1], // ᛉ
  [0.2, 0, 0.8, 1, 0.8, 0, 0.2, 1], // ᚷ
  [0.5, 0, 0.5, 1, 0.2, 0.3, 0.8, 0.7], // ᚾ
  [0.3, 0, 0.3, 1, 0.3, 0, 0.75, 0.25, 0.75, 0.25, 0.3, 0.5], // ᚹ
];

class WizardScene extends StyleScene {
  WizardScene();
  final _glyphs = SceneDots(33, 16, 3); // x, y, velocità

  @override
  void paint(Canvas canvas, Size size, double t, Color ink, bool light, List<Color> extra) {
    final w = size.width, h = size.height;
    final ring = stroke(sceneInk(ink, light ? 0.5 : 0.35), 1.2);
    for (final (r, a, n) in [(46.0, t / 4000, 12), (34.0, -t / 3000, 8), (22.0, t / 2000, 6)]) {
      canvas.save();
      canvas.translate(w * 0.72, h * 0.32);
      canvas.rotate(a);
      canvas.drawCircle(Offset.zero, r, ring);
      for (var i = 0; i < n; i++) {
        canvas.rotate(math.pi * 2 / n);
        canvas.drawLine(Offset(r - 4, 0), Offset(r + 4, 0), ring);
      }
      canvas.restore();
    }
    for (var i = 0; i < _glyphs.rows.length; i++) {
      final g = _glyphs.rows[i];
      final v = lerpRange(9, 24, g[2]);
      final y = frac(g[1] - v * t / 1000 / (h + 20)) * (h + 20) - 10;
      final x = g[0] * w;
      final p = stroke(sceneInk(ink, 0.25 + 0.35 * math.sin(t / 700 + x)), 1.2);
      final rune = _runes[i % _runes.length];
      for (var j = 0; j + 3 < rune.length; j += 4) {
        canvas.drawLine(Offset(x + rune[j] * 8, y + rune[j + 1] * 12),
            Offset(x + rune[j + 2] * 8, y + rune[j + 3] * 12), p);
      }
    }
  }
}

class MonkScene extends StyleScene {
  const MonkScene();
  static const _ringEvery = 1400.0, _ringSpeed = 0.042; // nuova onda ogni 1,4 s; px/ms

  @override
  void paint(Canvas canvas, Size size, double t, Color ink, bool light, List<Color> extra) {
    final c = Offset(size.width * 0.5, size.height * 0.42);
    final maxR = math.max(size.width, size.height);
    final newest = (t / _ringEvery).floor();
    for (var n = newest; n >= 0; n--) {
      final r = (t - n * _ringEvery) * _ringSpeed;
      if (r >= maxR) break;
      canvas.drawCircle(c, r, stroke(sceneInk(ink, (light ? 0.5 : 0.4) * (1 - r / maxR)), 1.5));
    }
    final k = 0.5 + 0.5 * math.sin(t / 900);
    canvas.drawCircle(
        c, 40, Paint()..shader = Gradient.radial(c, 40, [sceneInk(ink, 0.35 * k + 0.15), sceneInk(ink, 0)]));
  }
}
