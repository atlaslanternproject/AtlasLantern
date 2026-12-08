// PROTOTIPO dadi 3D: disegna il dado (facce, luce, numeri) da DicePhysics.
// Colori SOLO dai token del tema (AtlasPalette): corpo = primary sfumato verso lo
// sfondo con la luce, bordi = border, numeri = il testo del tema più leggibile sulla
// faccia (readableOn, 08/12/2026: con il testo blu notte dei pulsanti si perdevano).
// Se il dado sembra piatto: _light e _ambient; se è troppo "schiacciato": _focal.
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../theme/atlas_palette.dart';
import '../../theme/atlas_typography.dart';
import 'dice_math.dart';
import 'dice_mesh.dart';
import 'dice_physics.dart';

const _light = Vec3(-0.45, -0.6, 0.66); // dall'alto a sinistra, verso chi guarda
const double _ambient = 0.32;
const double _focal = 5; // prospettiva: più alto = più piatta

class DicePainter extends CustomPainter {
  DicePainter({required this.physics, required this.palette, required this.repaint})
      : super(repaint: repaint);

  final DicePhysics physics;
  final AtlasPalette palette;
  final Listenable repaint;

  @override
  void paint(Canvas canvas, Size size) {
    final mesh = physics.mesh, q = physics.orientation, r = physics.radius;
    final pts = [for (final p in mesh.points) q.rotate(p)];
    Offset project(Vec3 v) {
      final k = _focal / (_focal - v.z);
      return physics.position + Offset(v.x, v.y) * r * k;
    }

    final light = _light.normalized;
    final visible = [
      for (final f in mesh.faces)
        if (q.rotate(mesh.normal(f)).z > 0) f,
    ]..sort((a, b) => q.rotate(mesh.center(a)).z.compareTo(q.rotate(mesh.center(b)).z));
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeJoin = StrokeJoin.round
      ..color = palette.border;
    for (final f in visible) {
      final n = q.rotate(mesh.normal(f));
      final shade = (_ambient + (1 - _ambient) * math.max(0.0, n.dot(light))).clamp(0.0, 1.0);
      final path = Path()..addPolygon([for (final i in f.vertices) project(pts[i])], true);
      final face = Color.lerp(palette.background, palette.primary, shade)!;
      canvas.drawPath(path, Paint()..color = face);
      canvas.drawPath(path, edge);
      if (n.z > 0.3) _number(canvas, f, project(q.rotate(mesh.center(f))), n.z, face);
    }
  }

  void _number(Canvas canvas, DiceFace f, Offset at, double facing, Color face) {
    final big = physics.mesh.faces.length <= 6;
    final tp = TextPainter(
      text: TextSpan(
        text: '${f.value}',
        // Stile del risultato del tiro (tema), scalato sulla grandezza del dado.
        style: AtlasText.rollResult
            .copyWith(color: palette.readableOn(face).withValues(alpha: facing.clamp(0.0, 1.0))),
      ),
      textScaler: TextScaler.linear(
          physics.radius * (big ? 0.5 : 0.3) * facing / AtlasText.rollResult.fontSize!),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, at - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(DicePainter old) => old.physics != physics || old.palette != palette;
}
