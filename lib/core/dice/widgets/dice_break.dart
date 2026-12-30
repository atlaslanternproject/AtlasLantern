// FALLIMENTO CRITICO: il dado si spezza a metà (mockup 28/12/2026 "fallimento", regola 5 di Yato).
// Il contorno del dado del tiro (d4…d20, disegnato qui a linee come nel mockup: il modello 3D non si
// può tagliare) viene diviso lungo una crepa a zig-zag:
// le due metà si allontanano ruotando un poco e alcune schegge volano via. [progress] va da 0
// (dado intero) a 1 (metà ferme e lontane): lo muove dice_roll_effects.dart; con "Riduci
// animazioni" arriva subito a 1 (dado già spezzato, fermo).
// Leggero per un telefono di fascia media: due disegni del dado e poche schegge, nessuna immagine.
// Se le metà vanno troppo lontano o ruotano troppo: cambiare _spread e _tilt.
import 'dart:math';
import 'package:flutter/material.dart';
import '../../theme/atlas_palette.dart';
import '../dice_type.dart';

const double _spread = 0.30; // spostamento di ogni metà, rispetto alla misura del dado
const double _tilt = 0.18; // rotazione finale di ogni metà (radianti, circa 10°)

/// Punti della crepa (da 0 a 1, dall'alto in basso).
const List<Offset> _crack = [
  Offset(0.53, 0), Offset(0.45, 0.2), Offset(0.57, 0.38), Offset(0.46, 0.57), Offset(0.56, 0.78), Offset(0.48, 1),
];

class DiceBreak extends StatelessWidget {
  const DiceBreak({super.key, required this.type, required this.progress, this.size = 96});

  final DiceType type;
  final double progress;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = context.atlas.error;
    final t = Curves.easeOutCubic.transform(progress.clamp(0, 1));
    Widget half(bool left) => Transform.translate(
          offset: Offset((left ? -1 : 1) * _spread * size * t, 0),
          child: Transform.rotate(
            angle: (left ? -1 : 1) * _tilt * t,
            child: ClipPath(
              clipper: _HalfClipper(left: left),
              child: CustomPaint(size: Size.square(size), painter: _DieOutline(type, color)),
            ),
          ),
        );
    return SizedBox(
      width: size * (1 + 2 * _spread) + size * 0.2,
      height: size,
      child: Stack(alignment: Alignment.center, clipBehavior: Clip.none, children: [
        half(true),
        half(false),
        IgnorePointer(child: CustomPaint(size: Size.square(size), painter: _Shards(t, color))),
      ]),
    );
  }
}

class _HalfClipper extends CustomClipper<Path> {
  const _HalfClipper({required this.left});

  final bool left;

  @override
  Path getClip(Size s) {
    final edge = left ? 0.0 : s.width;
    final p = Path()..moveTo(edge, 0);
    for (final c in _crack) {
      p.lineTo(c.dx * s.width, c.dy * s.height);
    }
    return p
      ..lineTo(edge, s.height)
      ..close();
  }

  @override
  bool shouldReclip(_HalfClipper old) => old.left != left;
}

/// Schegge: piccoli triangoli che partono dalla crepa e svaniscono a metà strada.
class _Shards extends CustomPainter {
  _Shards(this.t, this.color);

  final double t;
  final Color color;

  @override
  void paint(Canvas canvas, Size s) {
    if (t <= 0) return;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = color.withValues(alpha: (1 - t * 0.6).clamp(0, 1));
    for (var i = 0; i < 6; i++) {
      final from = _crack[i];
      final dir = (i.isEven ? -1 : 1) * (0.25 + 0.1 * i);
      final c = Offset((from.dx + dir * t) * s.width, (from.dy - 0.15 * t) * s.height);
      final r = s.width * 0.05;
      final a = i + t * pi;
      canvas.drawPath(
        Path()
          ..moveTo(c.dx + r * cos(a), c.dy + r * sin(a))
          ..lineTo(c.dx + r * cos(a + 2.1), c.dy + r * sin(a + 2.1))
          ..lineTo(c.dx + r * cos(a + 4.2), c.dy + r * sin(a + 4.2))
          ..close(),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_Shards old) => old.t != t || old.color != color;
}

/// Contorno del dado a linee: la forma dipende dal numero di facce.
class _DieOutline extends CustomPainter {
  _DieOutline(this.type, this.color);

  final DiceType type;
  final Color color;

  static const _hex = [Offset(0.5, 0.02), Offset(0.93, 0.27), Offset(0.93, 0.73), Offset(0.5, 0.98), Offset(0.07, 0.73), Offset(0.07, 0.27)];
  static const _inner = [Offset(0.5, 0.27), Offset(0.79, 0.71), Offset(0.21, 0.71)];

  static List<Offset> _outline(DiceType t) => switch (t) {
        DiceType.d4 => const [Offset(0.5, 0.05), Offset(0.95, 0.9), Offset(0.05, 0.9)],
        DiceType.d6 => const [Offset(0.12, 0.12), Offset(0.88, 0.12), Offset(0.88, 0.88), Offset(0.12, 0.88)],
        DiceType.d8 => const [Offset(0.5, 0.03), Offset(0.95, 0.5), Offset(0.5, 0.97), Offset(0.05, 0.5)],
        DiceType.d10 || DiceType.d100 => const [Offset(0.5, 0.03), Offset(0.95, 0.45), Offset(0.5, 0.97), Offset(0.05, 0.45)],
        DiceType.d12 => const [Offset(0.5, 0.03), Offset(0.96, 0.36), Offset(0.78, 0.95), Offset(0.22, 0.95), Offset(0.04, 0.36)],
        DiceType.d20 || DiceType.d3 => _hex,
      };

  @override
  void paint(Canvas canvas, Size s) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeJoin = StrokeJoin.round
      ..color = color;
    Offset at(Offset o) => Offset(o.dx * s.width, o.dy * s.height);
    final outline = _outline(type);
    canvas.drawPath(Path()..addPolygon([for (final o in outline) at(o)], true), paint);
    if (outline == _hex) {
      // d20: triangolo centrale collegato ai vertici, come il disegno del mockup.
      canvas.drawPath(Path()..addPolygon([for (final o in _inner) at(o)], true), paint);
      for (final (a, b) in [(0, 0), (0, 1), (1, 1), (1, 2), (1, 3), (2, 3), (2, 4), (2, 5), (0, 5)]) {
        canvas.drawLine(at(_inner[a]), at(_hex[b]), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DieOutline old) => old.type != type || old.color != color;
}
