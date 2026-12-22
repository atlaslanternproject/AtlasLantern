// Effetti disegnati sopra Lucien (Q11-2): scintille, "!", "?", puntini, groviglio,
// goccia e aura, come nel mockup LucienVettoriale. Solo disegno, nessuna immagine.
// [t] va da 0 a 1 e si ripete (lo fa girare AtlasMascot); con "Riduci animazioni"
// AtlasMascot passa un valore fisso e l'effetto resta fermo e visibile.
// Colori dal tema (palette) e dalla mascotte (atlas_mascot_colors.dart).
// Se un effetto è nel punto sbagliato: cambiare le posizioni in proporzione (0..1).
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../theme/atlas_mascot_colors.dart';
import '../../theme/atlas_palette.dart';
import 'lucien_mood.dart';

class MascotEffectsPainter extends CustomPainter {
  MascotEffectsPainter({required this.effect, required this.t, required this.palette, this.pop = 1});

  final MascotEffect effect;
  final double t;
  final AtlasPalette palette;

  /// Comparsa di "!" e "?" (0..1), una volta a ogni cambio di espressione.
  final double pop;

  /// Onda 0..1..0 sfasata di [phase] (0..1).
  double _wave(double phase) => 0.5 - 0.5 * math.cos(2 * math.pi * (t + phase));

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    switch (effect) {
      case MascotEffect.none:
        return;
      case MascotEffect.aura:
        final a = mascotAuraAlpha * (0.5 + 0.5 * _wave(0));
        final r = s * (0.46 + 0.03 * _wave(0));
        final c = Offset(size.width / 2, size.height * 0.58);
        canvas.drawCircle(
          c,
          r,
          Paint()
            ..shader = RadialGradient(
              colors: [
                mascotMagic.withValues(alpha: a),
                mascotMagic.withValues(alpha: 0),
              ],
            ).createShader(Rect.fromCircle(center: c, radius: r)),
        );
      case MascotEffect.spark:
        for (final (x, y, ph) in const [(0.16, 0.22, 0.0), (0.84, 0.18, 0.33), (0.88, 0.52, 0.66)]) {
          _star(
            canvas,
            Offset(size.width * x, size.height * y),
            s * 0.05 * (0.7 + 0.4 * _wave(ph)),
            palette.gold.withValues(alpha: 0.2 + 0.8 * _wave(ph)),
          );
        }
      case MascotEffect.bang:
      case MascotEffect.quest:
        final grow = Curves.easeOutBack.transform(pop.clamp(0.0, 1.0));
        _glyph(
          canvas,
          effect == MascotEffect.bang ? '!' : '?',
          Offset(size.width * 0.84, size.height * 0.2),
          s * 0.16 * grow,
          effect == MascotEffect.bang ? palette.warning : palette.primary,
        );
      case MascotEffect.dots:
        for (var i = 0; i < 3; i++) {
          canvas.drawCircle(
            Offset(size.width * (0.74 + i * 0.06), size.height * 0.2),
            s * 0.018,
            Paint()..color = palette.textSecondary.withValues(alpha: 0.25 + 0.75 * _wave(i / 3)),
          );
        }
      case MascotEffect.drop:
        final p = t;
        final o = Offset(size.width * 0.78, size.height * (0.28 + 0.06 * p));
        final paint = Paint()
          ..color = palette.primary.withValues(alpha: p < 0.3 ? p / 0.3 : 1 - (p - 0.3) / 0.7);
        final d = s * 0.035;
        canvas.drawPath(
          Path()
            ..moveTo(o.dx, o.dy - d * 1.8)
            ..quadraticBezierTo(o.dx + d, o.dy - d * 0.2, o.dx, o.dy + d)
            ..quadraticBezierTo(o.dx - d, o.dy - d * 0.2, o.dx, o.dy - d * 1.8),
          paint,
        );
      case MascotEffect.scrib:
        final c = Offset(size.width * 0.82, size.height * 0.2);
        final r = s * 0.06;
        final path = Path()..moveTo(c.dx - r, c.dy);
        for (var i = 1; i <= 24; i++) {
          final a = i * 0.9 + t * 2 * math.pi;
          path.lineTo(c.dx + math.cos(a) * r * (0.5 + 0.5 * math.sin(i * 1.7)), c.dy + math.sin(a) * r * 0.6);
        }
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = s * 0.008
            ..color = palette.textSecondary,
        );
    }
  }

  void _star(Canvas canvas, Offset c, double r, Color color) {
    final path = Path();
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4 - math.pi / 2;
      final rr = i.isEven ? r : r * 0.3;
      final p = c + Offset(math.cos(a) * rr, math.sin(a) * rr);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(path..close(), Paint()..color = color);
  }

  /// "!" o "?" disegnati come forme (niente testo: misura dal riquadro [size]).
  void _glyph(Canvas canvas, String g, Offset c, double size, Color color) {
    if (size <= 0) return;
    final w = size * 0.16; // spessore del tratto
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round;
    final top = c.dy - size * 0.42;
    final dot = c.dy + size * 0.38;
    if (g == '!') {
      canvas.drawLine(Offset(c.dx, top), Offset(c.dx, c.dy + size * 0.14), stroke);
    } else {
      final r = size * 0.2;
      canvas.drawPath(
        Path()
          ..addArc(Rect.fromCircle(center: Offset(c.dx, top + r), radius: r), math.pi, math.pi * 1.5)
          ..lineTo(c.dx, c.dy + size * 0.14),
        stroke,
      );
    }
    canvas.drawCircle(Offset(c.dx, dot), w * 0.65, Paint()..color = color);
  }

  @override
  bool shouldRepaint(MascotEffectsPainter old) =>
      old.t != t || old.pop != pop || old.effect != effect || old.palette != palette;
}
