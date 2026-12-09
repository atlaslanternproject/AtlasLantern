// Pittore della mappa della Home (Q11-4, 09/12/2026, mockup Main): linee del terreno,
// dettagli dello stile (simbolo della classe; tentacoli per il Warlock, raggi per il
// Chierico, come nei mockup HomeWarlock/HomeChierico), strada dorata che scorre,
// alone di ogni luogo che pulsa (più forte sul luogo toccato) e i quattro luoghi.
// Tutto dipende solo dal tempo t (ms): niente stato che cresce. La tavola 390 × 564
// è adattata allo spazio con [fit] (home_map_layout.dart).
// Se la strada si vede troppo: abbassare _roadAlpha. Aloni: _glowAlpha.
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/rendering.dart';
import '../../../../core/theme/atlas_style.dart';
import '../../../../core/widgets/class_symbols/class_symbol.dart';
import '../../domain/home_place.dart';
import 'home_map_layout.dart';
import 'map_places.dart';

const double _roadAlpha = 0.75;
const double _glowAlpha = 0.3;
const Map<HomePlace, double> _glowRadius = {
  HomePlace.tower: 46,
  HomePlace.library: 50,
  HomePlace.tavern: 50,
  HomePlace.table: 52,
};

/// Pezzi della strada (trattini da 2 ogni 12), calcolati una volta sola.
final PathMetric _road = homeRoad().computeMetrics().first;

class HomeMapPainter extends CustomPainter {
  HomeMapPainter({
    required this.time,
    required this.ink,
    required this.style,
    this.pressed,
    this.hovered,
    this.room = 0,
  }) : super(repaint: time);

  final ValueListenable<double> time;
  final MapInk ink;
  final String style;
  final HomePlace? pressed;

  /// Luogo sotto il mouse: alone più forte e disegno un po' più grande.
  final HomePlace? hovered;

  /// Spazio sotto la tavola per le etichette (come in home_map.dart).
  final double room;

  @override
  void paint(Canvas canvas, Size size) {
    final t = time.value;
    final fit = HomeMapFit(size, room: room);
    canvas.save();
    canvas.translate(fit.offset.dx, fit.offset.dy);
    canvas.scale(fit.scale);
    _terrain(canvas, fit);
    _styleDetails(canvas, t);
    _roadDashes(canvas, t);
    for (final place in HomePlace.values) {
      canvas.save();
      canvas.translate(place.at.dx, place.at.dy);
      _glow(canvas, place, t);
      if (place == hovered) canvas.scale(1.06);
      paintPlace(canvas, place, t, ink);
      canvas.restore();
    }
    canvas.restore();
  }

  /// Curve di livello leggere su tutta la larghezza (anche fuori dalla tavola).
  void _terrain(Canvas k, HomeMapFit fit) {
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..color = ink.line.withValues(alpha: 0.14);
    final l = -fit.offset.dx / fit.scale - 10;
    final r = homeMapBoard.width - l;
    for (final y in [60.0, 250.0, 430.0]) {
      final w = (r - l) / 4;
      k.drawPath(
        Path()
          ..moveTo(l, y)
          ..cubicTo(l + w, y - 40, l + 2 * w, y + 30, l + 2.5 * w, y - 10)
          ..cubicTo(l + 3 * w, y - 40, l + 3.6 * w, y - 20, r, y + 10),
        p,
      );
    }
  }

  void _styleDetails(Canvas k, double t) {
    if (style == styleWarlock) {
      final p = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round
        ..color = ink.accent.withValues(alpha: 0.35);
      final sway = 6 * math.sin(t / 800);
      k.drawPath(
        Path()
          ..moveTo(0, 564)
          ..cubicTo(10, 500, -10 + sway, 470, 20, 420)
          ..cubicTo(40 + sway, 360, 30, 350, 18, 330),
        p,
      );
      k.drawPath(
        Path()
          ..moveTo(390, 564)
          ..cubicTo(376, 512, 400 - sway, 470, 368, 430)
          ..cubicTo(352 - sway, 380, 360, 360, 376, 340),
        p,
      );
    } else if (style == styleCleric) {
      final p = Paint()
        ..strokeWidth = 16
        ..color = ink.accent.withValues(
          alpha: 0.05 + 0.03 * math.sin(t / 1500),
        );
      for (final x in [40.0, 140.0, 250.0, 360.0]) {
        k.drawLine(const Offset(195, -40), Offset(x, 600), p);
      }
    }
    paintClassSymbol(
      k,
      style,
      const Offset(195, 40),
      22,
      t,
      ink.accent.withValues(alpha: 0.7),
    );
  }

  void _roadDashes(Canvas k, double t) {
    final p = Paint()
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = ink.gold.withValues(alpha: _roadAlpha);
    final shift = (t / 3000 * 40) % 12; // scorre di 40 ogni 3 s, come il mockup
    for (var d = shift; d < _road.length; d += 12) {
      final a = _road.getTangentForOffset(d)?.position;
      final b = _road
          .getTangentForOffset(math.min(d + 2, _road.length))
          ?.position;
      if (a != null && b != null) k.drawLine(a, b, p);
    }
  }

  void _glow(Canvas k, HomePlace place, double t) {
    final wave = 0.5 + 0.5 * math.sin((t / 3200) * 2 * math.pi + place.index);
    final on = place == pressed;
    final hover = place == hovered;
    final r = _glowRadius[place]! * (1 + 0.12 * wave) * (on ? 1.15 : hover ? 1.1 : 1);
    final a = on ? 0.6 : hover ? 0.5 : _glowAlpha * (0.6 + 0.6 * wave);
    k.drawCircle(
      Offset.zero,
      r,
      Paint()..color = ink.accent.withValues(alpha: a.clamp(0.0, 1.0)),
    );
  }

  @override
  bool shouldRepaint(HomeMapPainter old) =>
      old.style != style ||
      old.pressed != pressed ||
      old.hovered != hovered ||
      old.ink.accent != ink.accent ||
      old.ink.fill != ink.fill ||
      old.ink.line != ink.line;
}
