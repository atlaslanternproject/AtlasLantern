// Scene di Pietra e Pergamena (stili di base, 08/12/2026), dall'anteprima approvata:
// - Pietra: polvere che scende piano e brilla (le venature sono nella texture fissa);
// - Pergamena: righe di scrittura che ondeggiano appena + macchie che respirano.
// Velocità in pixel al secondo; opacità come nell'anteprima (× sceneStrength).
import 'dart:math' as math;
import 'dart:ui';
import 'style_scene.dart';

class StoneScene extends StyleScene {
  StoneScene();
  final _dust = SceneDots(11, 40, 4); // x, y, velocità, raggio

  @override
  void paint(Canvas canvas, Size size, double t, Color ink, bool light, List<Color> extra) {
    for (final d in _dust.rows) {
      final v = lerpRange(3, 12, d[2]); // px/s
      final y = frac(d[1] + v * t / 1000 / size.height) * size.height;
      final x = d[0] * size.width;
      final a = 0.35 + 0.25 * math.sin(t / 900 + x);
      canvas.drawCircle(Offset(x, y), lerpRange(0.5, 1.6, d[3]), fill(sceneInk(ink, a)));
    }
  }
}

class ParchmentScene extends StyleScene {
  ParchmentScene();
  final _lines = SceneDots(12, 14, 1); // sfasamento dell'onda
  final _blots = SceneDots(13, 12, 4); // x, y, raggio, fase

  @override
  void paint(Canvas canvas, Size size, double t, Color ink, bool light, List<Color> extra) {
    final line = stroke(sceneInk(ink, light ? 0.35 : 0.2), 1);
    for (var i = 0; i < _lines.rows.length; i++) {
      final base = 20 + i * size.height / _lines.rows.length;
      final o = _lines.rows[i][0] * 6;
      final path = Path();
      for (var x = 0.0; x <= size.width; x += 6) {
        final y = base + math.sin(x / 40 + o + t / 3000) * 2;
        x == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
      canvas.drawPath(path, line);
    }
    for (final b in _blots.rows) {
      final phase = b[3] * math.pi + t * 0.004 * 60 / 1000;
      final s = math.sin(phase);
      canvas.drawCircle(Offset(b[0] * size.width, b[1] * size.height),
          lerpRange(2, 6, b[2]) * (1 + s * 0.3), fill(sceneInk(ink, 0.25 * s.abs())));
    }
  }
}
