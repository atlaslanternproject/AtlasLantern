// Disegno del simbolo di Atlas (bussola + lanterna, logo approvato il 03/12/2026),
// con la STESSA geometria del file atlas_simbolo.svg (riquadro 400×400, centro 256,200).
// Disegnato con il codice (non un'immagine) per due motivi: i colori vengono dal tema
// (la lanterna bianca sparirebbe nel tema chiaro) e AtlasLoader può accendere le
// punte una alla volta. Lo usano AtlasBrand (logo fermo) e AtlasLoader (animazione).
// Se il disegno non coincide con il logo: confrontare i numeri con l'SVG.
import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Come appare il simbolo in un istante.
class AtlasEmblemLook {
  const AtlasEmblemLook({
    required this.pointsLit,
    required this.flame,
    this.ringOpacity = 1,
    this.pointOffOpacity = 1,
    this.glow = 0,
  });

  /// Logo fermo: tutto acceso come nel file, senza aloni.
  static const logo = AtlasEmblemLook(pointsLit: [false, false, false, false], flame: 1);

  /// Punte accese in ordine N, E, S, O (accesa = piena e con alone).
  final List<bool> pointsLit;

  /// Grandezza della fiamma, 0–1 (cresce dalla base).
  final double flame;

  /// Opacità di cerchio e tacche (spenti 0,35, accesi 1).
  final double ringOpacity;

  /// Opacità delle punte spente (logo 1, caricamento 0,25).
  final double pointOffOpacity;

  /// Alone dorato attorno alla fiamma, 0–1.
  final double glow;
}

class AtlasEmblemPainter extends CustomPainter {
  AtlasEmblemPainter({
    required this.look,
    required this.line,
    required this.lantern,
    required this.flameColor,
  });

  final AtlasEmblemLook look;
  final Color line; // azzurro (token emblemLine)
  final Color lantern; // corpo della lanterna (token textPrimary)
  final Color flameColor; // oro (token emblemFlame)

  static const _c = Offset(256, 200); // centro nel riquadro dell'SVG

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide / 400;
    canvas.save();
    canvas.translate((size.width - 400 * s) / 2, (size.height - 400 * s) / 2);
    canvas.scale(s);
    canvas.translate(-56, 0);
    _ring(canvas);
    _points(canvas);
    _lantern(canvas);
    canvas.restore();
  }

  Paint _stroke(Color c, double w) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  double _rad(double deg) => deg * math.pi / 180;

  void _ring(Canvas canvas) {
    final p = _stroke(line.withValues(alpha: line.a * look.ringOpacity), 5);
    final rect = Rect.fromCircle(center: _c, radius: 130);
    // 8 archi di 29° con i vuoti sulle punte e sulle tacche (come l'SVG).
    for (var k = 0; k < 8; k++) {
      canvas.drawArc(rect, _rad(-82 + 45.0 * k), _rad(29), false, p);
    }
    // 4 tacche in diagonale, da 118 a 152 dal centro.
    for (var k = 0; k < 4; k++) {
      final a = _rad(-45 + 90.0 * k);
      final dir = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(_c + dir * 118, _c + dir * 152, p);
    }
  }

  void _points(Canvas canvas) {
    // Punta verso l'alto (N), ruotata di 90° per E, S, O.
    final diamond = Path()
      ..moveTo(256, 25)
      ..lineTo(265, 75)
      ..lineTo(256, 92)
      ..lineTo(247, 75)
      ..close();
    for (var i = 0; i < 4; i++) {
      final lit = look.pointsLit[i];
      canvas.save();
      canvas.translate(_c.dx, _c.dy);
      canvas.rotate(_rad(90.0 * i));
      canvas.translate(-_c.dx, -_c.dy);
      if (lit) {
        canvas.drawPath(diamond, Paint()
          ..color = line.withValues(alpha: .55)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));
        canvas.drawPath(diamond, Paint()..color = line.withValues(alpha: .35));
      }
      canvas.drawPath(diamond, _stroke(line.withValues(alpha: lit ? 1 : look.pointOffOpacity), 4));
      canvas.restore();
    }
  }

  void _lantern(Canvas canvas) {
    canvas.save();
    canvas.translate(256, 205);
    canvas.scale(1.25);
    final p = _stroke(lantern, 5);
    canvas.drawCircle(const Offset(0, -62), 8, p);
    canvas.drawPath(Path()
      ..moveTo(-30, -34)
      ..lineTo(0, -54)
      ..lineTo(30, -34)
      ..close(), p);
    canvas.drawLine(const Offset(-26, -34), const Offset(-26, 30), p);
    canvas.drawLine(const Offset(26, -34), const Offset(26, 30), p);
    canvas.drawLine(const Offset(-34, -34), const Offset(34, -34), p);
    canvas.drawLine(const Offset(-34, 30), const Offset(34, 30), p);
    canvas.drawPath(Path()
      ..moveTo(-20, 30)
      ..lineTo(0, 48)
      ..lineTo(20, 30), p);
    if (look.glow > 0) {
      canvas.drawCircle(const Offset(0, 2), 22, Paint()
        ..color = flameColor.withValues(alpha: .55 * look.glow)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));
    }
    if (look.flame > 0) {
      // La fiamma cresce dalla base (0, 18).
      canvas.save();
      canvas.translate(0, 18);
      canvas.scale(look.flame);
      canvas.translate(0, -18);
      canvas.drawPath(Path()
        ..moveTo(0, -14)
        ..cubicTo(-10, -2, -10, 12, 0, 18)
        ..cubicTo(10, 12, 10, -2, 0, -14)
        ..close(), Paint()..color = flameColor);
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(AtlasEmblemPainter old) =>
      old.look != look || old.line != line || old.lantern != lantern || old.flameColor != flameColor;
}
