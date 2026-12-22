// Scene delle classi, gruppo 3 (08/12/2026), dall'anteprima approvata, in funzione del tempo:
// - Paladino: aura che pulsa dietro uno scudo con la croce + scintille di luce che salgono;
// - Ranger: raffiche di vento, bussola che oscilla, una freccia ogni qualche secondo;
// - Stregone: in scene_sorcerer.dart;
// - Warlock: fuochi fatui che vagano + un occhio che si apre e si chiude.

import 'dart:math' as math;
import 'dart:ui';
import 'style_scene.dart';

class PaladinScene extends StyleScene {
  PaladinScene();
  final _motes = SceneDots(41, 30, 3); // x, y, velocità

  @override
  void paint(Canvas canvas, Size size, double t, Color ink, bool light, List<Color> extra) {
    final w = size.width, h = size.height;
    final c = Offset(w * 0.75, h * 0.3);
    final k = 0.5 + 0.5 * math.sin(t / 1100);
    canvas.drawCircle(
        c, 90, Paint()..shader = Gradient.radial(c, 90, [sceneInk(ink, 0.35 * k + 0.1), sceneInk(ink, 0)]));
    final line = stroke(sceneInk(ink, 0.5 + 0.3 * k), 1.6);
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.drawPath(
        Path()
          ..moveTo(0, -30)
          ..lineTo(24, -20)
          ..lineTo(24, 2)
          ..quadraticBezierTo(24, 22, 0, 34)
          ..quadraticBezierTo(-24, 22, -24, 2)
          ..lineTo(-24, -20)
          ..close(),
        line);
    canvas.drawLine(const Offset(0, -18), const Offset(0, 22), line);
    canvas.drawLine(const Offset(-12, -2), const Offset(12, -2), line);
    canvas.restore();
    final mote = fill(sceneInk(ink, 0.6));
    for (final m in _motes.rows) {
      final y = frac(m[1] - lerpRange(12, 36, m[2]) * t / 1000 / h) * h;
      canvas.drawRect(Rect.fromLTWH(m[0] * w, y, 1.6, 1.6), mote);
    }
  }
}

class RangerScene extends StyleScene {
  RangerScene();
  final _wind = SceneDots(42, 12, 4); // x, y, lunghezza, velocità
  static const _arrowEvery = 3250.0, _arrowFlight = 900.0;

  @override
  void paint(Canvas canvas, Size size, double t, Color ink, bool light, List<Color> extra) {
    final w = size.width, h = size.height;
    final gust = stroke(sceneInk(ink, light ? 0.35 : 0.22), 1);
    for (final d in _wind.rows) {
      final l = lerpRange(30, 80, d[2]);
      final x = frac(d[0] + lerpRange(60, 144, d[3]) * t / 1000 / (w + 2 * l)) * (w + 2 * l) - l;
      final y = d[1] * h;
      canvas.drawLine(Offset(x, y), Offset(x + l, y - l * 0.08), gust);
    }
    final needle = stroke(sceneInk(ink, 0.45), 1);
    canvas.save();
    canvas.translate(w * 0.78, h * 0.28);
    canvas.rotate(math.sin(t / 1500) * 0.3);
    canvas.drawCircle(Offset.zero, 26, needle);
    canvas.drawPath(
        Path()
          ..moveTo(0, -20)
          ..lineTo(5, 0)
          ..lineTo(0, 20)
          ..lineTo(-5, 0)
          ..close(),
        needle);
    canvas.restore();
    final n = (t / _arrowEvery).floor();
    final k = (t - n * _arrowEvery) / _arrowFlight;
    if (k >= 1) return;
    final y = lerpRange(h * 0.2, h * 0.6, math.Random(n).nextDouble());
    final x = -40 + k * (w + 80);
    canvas.drawLine(Offset(x - 30, y + 6), Offset(x, y), stroke(sceneInk(ink, 0.8), 2));
  }
}

class WarlockScene extends StyleScene {
  WarlockScene();
  final _wisps = SceneDots(44, 7, 3); // x, y, fase

  @override
  void paint(Canvas canvas, Size size, double t, Color ink, bool light, List<Color> extra) {
    final w = size.width, h = size.height;
    for (final m in _wisps.rows) {
      final a = m[2] * 7 + 0.24 * t / 1000;
      final c = Offset(m[0] * w + 75 * math.sin(a), m[1] * h - 58 * math.cos(a * 1.3));
      canvas.drawCircle(
          c, 70, Paint()..shader = Gradient.radial(c, 70, [sceneInk(ink, light ? 0.28 : 0.2), sceneInk(ink, 0)]));
    }
    final cyc = (t % 6000) / 6000;
    final open = cyc < 0.15
        ? cyc / 0.15
        : cyc < 0.7
            ? 1.0
            : cyc < 0.85
                ? 1 - (cyc - 0.7) / 0.15
                : 0.0;
    canvas.save();
    canvas.translate(w * 0.72, h * 0.3);
    canvas.drawPath(
        Path()
          ..moveTo(-34, 0)
          ..quadraticBezierTo(0, -26 * open, 34, 0)
          ..quadraticBezierTo(0, 26 * open, -34, 0),
        stroke(sceneInk(ink, 0.6), 1.5));
    if (open > 0.2) {
      canvas.drawOval(
          Rect.fromCenter(center: Offset(math.sin(t / 900) * 8, 0), width: 8, height: 18 * open),
          fill(sceneInk(ink, 0.8 * open)));
    }
    canvas.rotate(t / 5000);
    final dash = fill(sceneInk(ink, 0.4));
    for (var i = 0; i < 6; i++) {
      canvas.rotate(math.pi / 3);
      canvas.drawRect(const Rect.fromLTWH(44, -1, 6, 2), dash);
    }
    canvas.restore();
  }
}
