// Guide di Lucien — IL "FARO" (09/12/2026): scurisce tutto tranne un rettangolo
// arrotondato ([hole]) e gli disegna intorno un riquadro luminoso del colore dello
// stile. Senza [hole] scurisce tutto. Colori dal tema (scrim, primary).
// Se il riquadro è poco visibile: _frame (spessore) o _blur (alone).
import 'package:flutter/rendering.dart';

const double _frame = 3;
const double _blur = 10;

class SpotlightPainter extends CustomPainter {
  SpotlightPainter({required this.hole, required this.radius, required this.scrim, required this.glow});

  final Rect? hole;
  final double radius;
  final Color scrim;
  final Color glow;

  @override
  void paint(Canvas canvas, Size size) {
    final all = Path()..addRect(Offset.zero & size);
    if (hole == null) {
      canvas.drawPath(all, Paint()..color = scrim);
      return;
    }
    final r = RRect.fromRectAndRadius(hole!, Radius.circular(radius));
    canvas.drawPath(Path.combine(PathOperation.difference, all, Path()..addRRect(r)), Paint()..color = scrim);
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

  @override
  bool shouldRepaint(SpotlightPainter old) =>
      old.hole != hole || old.scrim != scrim || old.glow != glow || old.radius != radius;
}
