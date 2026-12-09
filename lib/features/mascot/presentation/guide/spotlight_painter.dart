// Guide di Lucien — IL "FARO" (09/12/2026): scurisce tutto tranne i rettangoli
// arrotondati ([holes], anche più di uno: prove del 09/12/2026) e gli disegna intorno un riquadro luminoso del colore dello
// stile. Senza [hole] scurisce tutto. Colori dal tema (scrim, primary).
// Se il riquadro è poco visibile: _frame (spessore) o _blur (alone).
import 'package:flutter/rendering.dart';

const double _frame = 3;
const double _blur = 10;

class SpotlightPainter extends CustomPainter {
  SpotlightPainter({required this.holes, required this.radius, required this.scrim, required this.glow});

  final List<Rect> holes;
  final double radius;
  final Color scrim;
  final Color glow;

  @override
  void paint(Canvas canvas, Size size) {
    final all = Path()..addRect(Offset.zero & size);
    final cut = Path();
    final rects = [for (final h in holes) RRect.fromRectAndRadius(h, Radius.circular(radius))];
    for (final r in rects) {
      cut.addRRect(r);
    }
    canvas.drawPath(Path.combine(PathOperation.difference, all, cut), Paint()..color = scrim);
    for (final r in rects) {
      canvas.drawRRect(
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = _frame * 2
          ..color = glow.withValues(alpha: .5)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, _blur),
      );
      canvas.drawRRect(
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = _frame
          ..color = glow,
      );
    }
  }

  @override
  bool shouldRepaint(SpotlightPainter old) =>
      !_same(old.holes, holes) || old.scrim != scrim || old.glow != glow || old.radius != radius;
}

bool _same(List<Rect> a, List<Rect> b) =>
    a.length == b.length && [for (var i = 0; i < a.length; i++) a[i] == b[i]].every((x) => x);
