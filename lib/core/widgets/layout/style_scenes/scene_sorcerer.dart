// Scena dello Stregone (08/12/2026): scaglie di drago con un'onda di luce che scorre
// + scintille di magia selvaggia che rimbalzano.
// Veloce (regola della fluidità): le ~1300 scaglie si disegnano UNA volta in
// un'immagine (_grid); a ogni fotogramma l'immagine si copia due volte: tenue, e
// accesa da una sfumatura a onda che scorre (stessa onda di prima: sin(t/800 + x/40 + y/30)).
// Se l'onda sembra a gradini: aumentare _stops.
import 'dart:math' as math;
import 'dart:ui';
import '../../../theme/atlas_selection.dart' show sceneMask;
import 'style_scene.dart';

class SorcererScene extends StyleScene {
  SorcererScene();
  final _sparks = SceneDots(43, 30, 5); // x, y, vx, vy, colore
  static const int _stops = 16; // punti della sfumatura per un'onda intera
  Image? _grid;
  Size? _size;
  double _ratio = 1;

  /// Scaglie in bianco, disegnate una volta (alla risoluzione dello schermo).
  void _build(Size size) {
    _grid?.dispose();
    _ratio = PlatformDispatcher.instance.views.firstOrNull?.devicePixelRatio ?? 1;
    final rec = PictureRecorder();
    final c = Canvas(rec)..scale(_ratio);
    final path = Path();
    for (var y = 0.0; y < size.height + 20; y += 18) {
      for (var x = (y / 18).round().isOdd ? 9.0 : 0.0; x < size.width + 20; x += 18) {
        path.addArc(Rect.fromCircle(center: Offset(x, y), radius: 9), 0, math.pi);
      }
    }
    c.drawPath(path, stroke(sceneMask, 1));
    final pic = rec.endRecording();
    _grid = pic.toImageSync((size.width * _ratio).ceil(), (size.height * _ratio).ceil());
    pic.dispose();
    _size = size;
  }

  @override
  void paint(Canvas canvas, Size size, double t, Color ink, bool light, List<Color> extra) {
    final w = size.width, h = size.height;
    if (_size != size || _grid == null) _build(size);
    final grid = _grid!;
    final rect = Offset.zero & size;
    final src = Rect.fromLTWH(0, 0, grid.width.toDouble(), grid.height.toDouble());
    Paint tint(double a) => Paint()..colorFilter = ColorFilter.mode(sceneInk(ink, a), BlendMode.srcIn);
    // 1. tutte le scaglie, tenui.
    canvas.drawImageRect(grid, src, rect, tint(light ? 0.18 : 0.08));
    // 2. la parte accesa (+0,18 al massimo dell'onda), modulata dall'onda che scorre.
    //    Onda lungo la direzione (1/40, 1/30): periodo 2π / |d| pixel.
    const dx = 1 / 40, dy = 1 / 30;
    final len = math.sqrt(dx * dx + dy * dy);
    final period = 2 * math.pi / len;
    final dir = const Offset(dx, dy) / len;
    final shift = (t / 800) / len; // l'onda avanza col tempo
    final start = dir * -shift;
    canvas.saveLayer(rect, Paint());
    canvas.drawImageRect(grid, src, rect, tint(0.18));
    canvas.drawRect(
      rect,
      Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = Gradient.linear(start, start + dir * period, [
          for (var i = 0; i <= _stops; i++)
            sceneMask.withValues(alpha: 0.5 + 0.5 * math.sin(2 * math.pi * i / _stops)),
        ], [
          for (var i = 0; i <= _stops; i++) i / _stops
        ], TileMode.repeated),
    );
    canvas.restore();
    if (extra.isEmpty) return;
    for (final e in _sparks.rows) {
      // Rimbalzano sui bordi (onda a triangolo) con un piccolo tremolio.
      double bounce(double start, double v, double span) {
        final p = (start * span + v * t / 1000) % (2 * span);
        return p < span ? p : 2 * span - p;
      }

      final x = bounce(e[0], lerpRange(-36, 36, e[2]).abs() + 6, w) + math.sin(t / 300 + e[1] * 9) * 4;
      final y = bounce(e[1], lerpRange(-36, 36, e[3]).abs() + 6, h) + math.cos(t / 300 + e[0] * 9) * 4;
      final color = extra[(e[4] * extra.length).floor().clamp(0, extra.length - 1)];
      canvas.drawCircle(Offset(x, y), 1.8, fill(sceneInk(color, 0.7)));
    }
  }
}
