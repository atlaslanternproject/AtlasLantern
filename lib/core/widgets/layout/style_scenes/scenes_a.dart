// Scene delle classi, gruppo 1 (08/12/2026), dall'anteprima approvata
// (risorse/grafica/Animations/stili_classe.html), riscritte in funzione del tempo:
// - Barbaro: bagliore dal basso, tre graffi che pulsano, braci che salgono;
// - Bardo: onde sonore + note che attraversano lo schermo;
// - Chierico: raggi di luce dall'alto che oscillano + pulviscolo che sale;
// - Druido: rami che crescono dal basso a sinistra + foglie che cadono girando.
// Velocità in px/s (anteprima: px per fotogramma × 60).
import 'dart:math' as math;
import 'dart:ui';
import 'style_scene.dart';

class BarbarianScene extends StyleScene {
  BarbarianScene();
  final _embers = SceneDots(21, 55, 5); // x, y, velocità, raggio, fase

  @override
  void paint(Canvas canvas, Size size, double t, Color ink, bool light, List<Color> extra) {
    final w = size.width, h = size.height;
    canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..shader = Gradient.linear(Offset(0, h), Offset(0, h * 0.4),
              [sceneInk(ink, light ? 0.35 : 0.28), sceneInk(ink, 0)]));
    final k = 0.5 + 0.5 * math.sin(t / 700);
    final claw = stroke(sceneInk(ink, 0.18 + 0.25 * k), 4);
    for (var i = 0; i < 3; i++) {
      canvas.drawLine(Offset(w * 0.55 + i * 16, h * 0.25), Offset(w * 0.75 + i * 16, h * 0.7), claw);
    }
    for (final e in _embers.rows) {
      final v = lerpRange(18, 66, e[2]);
      final y = frac(lerpRange(0.3, 1, e[1]) - v * t / 1000 / h) * h;
      final x = e[0] * w + 10 * math.sin(t / 400 + e[4] * 7);
      canvas.drawCircle(Offset(x, y), lerpRange(1, 2.6, e[3]), fill(sceneInk(ink, 0.6 * y / h + 0.1)));
    }
  }
}

class BardScene extends StyleScene {
  BardScene();
  final _notes = SceneDots(22, 9, 4); // x, y, velocità, rotazione

  @override
  void paint(Canvas canvas, Size size, double t, Color ink, bool light, List<Color> extra) {
    final w = size.width, h = size.height;
    for (var k = 0; k < 5; k++) {
      final path = Path();
      for (var x = 0.0; x <= w; x += 5) {
        final y = h * 0.45 + k * 9 + math.sin(x / 50 + t / 900 + k * 0.6) * 18 * math.sin(t / 2500 + k);
        x == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
      canvas.drawPath(path, stroke(sceneInk(ink, (light ? 0.35 : 0.22) - k * 0.03), 1.2));
    }
    final color = sceneInk(ink, 0.55);
    for (final n in _notes.rows) {
      final v = lerpRange(12, 30, n[2]);
      final x = frac(n[0] + v * t / 1000 / (w + 20)) * (w + 20) - 10;
      final y = n[1] * h + 6 * math.sin(t / 600 + x / 50);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(lerpRange(-0.5, 0.5, n[3]));
      canvas.save();
      canvas.rotate(-0.4);
      canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: 10, height: 7), fill(color));
      canvas.restore();
      canvas.drawPath(
          Path()
            ..moveTo(4, -1)
            ..lineTo(4, -16)
            ..lineTo(10, -12),
          stroke(color, 1.2));
      canvas.restore();
    }
  }
}

class ClericScene extends StyleScene {
  ClericScene();
  final _motes = SceneDots(23, 40, 4); // x, y, velocità, raggio

  @override
  void paint(Canvas canvas, Size size, double t, Color ink, bool light, List<Color> extra) {
    final w = size.width, h = size.height;
    final origin = Offset(w * 0.5, -20);
    for (var i = 0; i < 9; i++) {
      final a = -0.9 + i * 0.22 + math.sin(t / 3000) * 0.08;
      Offset at(double angle, double len) => origin + Offset(math.sin(angle), math.cos(angle)) * len;
      canvas.drawPath(
          Path()
            ..moveTo(origin.dx, origin.dy)
            ..lineTo(at(a - 0.05, h * 1.3).dx, at(a - 0.05, h * 1.3).dy)
            ..lineTo(at(a + 0.05, h * 1.3).dx, at(a + 0.05, h * 1.3).dy)
            ..close(),
          Paint()
            ..shader = Gradient.linear(
                origin, at(a, h), [sceneInk(ink, light ? 0.4 : 0.32), sceneInk(ink, 0)]));
    }
    for (final m in _motes.rows) {
      final v = lerpRange(6, 21, m[2]);
      final y = frac(m[1] - v * t / 1000 / h) * h;
      final x = m[0] * w;
      canvas.drawCircle(Offset(x, y), lerpRange(0.6, 1.8, m[3]),
          fill(sceneInk(ink, 0.5 + 0.4 * math.sin(t / 500 + x))));
    }
  }
}

class DruidScene extends StyleScene {
  DruidScene();
  final _leaves = SceneDots(24, 14, 4); // x, y, velocità, grandezza

  @override
  void paint(Canvas canvas, Size size, double t, Color ink, bool light, List<Color> extra) {
    final w = size.width, h = size.height;
    final vine = stroke(sceneInk(ink, light ? 0.4 : 0.25), 2);
    for (var k = 0; k < 3; k++) {
      final path = Path()..moveTo(-10, h - k * 12);
      for (var x = 0.0; x < w * 0.5; x += 8) {
        path.lineTo(x, h - k * 12 - x * 0.6 + math.sin(x / 20 + t / 1500 + k) * 6);
      }
      canvas.drawPath(path, vine);
    }
    final leaf = fill(sceneInk(ink, 0.45));
    for (var i = 0; i < _leaves.rows.length; i++) {
      final f = _leaves.rows[i];
      final v = lerpRange(18, 48, f[2]);
      final y = frac(f[1] + v * t / 1000 / (h + 20)) * (h + 20) - 10;
      final a = i + t * 1.2 / 1000; // girano piano
      final x = f[0] * w - 30 * math.cos(a);
      final r = lerpRange(0.6, 1.2, f[3]);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(a);
      canvas.scale(r, r);
      canvas.drawPath(
          Path()
            ..moveTo(0, -8)
            ..quadraticBezierTo(7, 0, 0, 8)
            ..quadraticBezierTo(-7, 0, 0, -8),
          leaf);
      canvas.restore();
    }
  }
}
