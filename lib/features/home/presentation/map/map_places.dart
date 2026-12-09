// Disegno dei cinque luoghi della mappa (Q11-4, 09/12/2026, forme del mockup Main):
// Torre, Biblioteca, Taverna, Tavolo da gioco, Fucina. Ogni luogo è disegnato intorno
// all'origine (il canvas è già spostato sul luogo), in unità della tavola 390 × 564.
// Animazioni leggere, tutte dal tempo t (ms): finestre che tremolano, fumo del camino,
// scintille della Fucina. Con t fermo (Riduci animazioni) il disegno è immobile.
// Se una forma è storta: cambiare le coordinate qui (sono quelle del mockup).
import 'dart:math' as math;
import 'dart:ui';
import '../../../../core/theme/atlas_map_colors.dart';
import '../../domain/home_place.dart';

/// Colori di un disegno della mappa (dalla tavolozza dello stile).
class MapInk {
  const MapInk({
    required this.fill,
    required this.line,
    required this.accent,
    required this.gold,
  });
  final Color fill;
  final Color line;
  final Color accent;
  final Color gold;
}

Paint _stroke(Color c, [double w = 2]) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeJoin = StrokeJoin.round
  ..color = c;
Paint _fill(Color c) => Paint()..color = c;

/// Tremolio di una luce (come l'animazione "flick" del mockup, 2,4 s).
double flicker(double t, [double shift = 0]) {
  final x = ((t + shift) / 2400) % 1;
  return 0.75 + 0.2 * math.sin(x * 2 * math.pi) * math.cos(x * 5 * math.pi);
}

/// Disegna [place] all'istante [t].
void paintPlace(Canvas k, HomePlace place, double t, MapInk ink) {
  final body = _fill(ink.fill);
  final edge = _stroke(ink.line);
  Paint lamp([double s = 0]) => _fill(mapLamp.withValues(alpha: flicker(t, s)));
  switch (place) {
    case HomePlace.tower:
      final walls = Path()
        ..moveTo(-12, 34)
        ..lineTo(-9, -18)
        ..lineTo(9, -18)
        ..lineTo(12, 34)
        ..close();
      final roof = Path()
        ..moveTo(-14, -18)
        ..lineTo(0, -42)
        ..lineTo(14, -18)
        ..close();
      k
        ..drawPath(walls, body)
        ..drawPath(walls, edge)
        ..drawPath(roof, body)
        ..drawPath(roof, edge);
      k.drawCircle(
        const Offset(0, -6),
        4,
        _fill(ink.accent.withValues(alpha: flicker(t, 300))),
      );
      k.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-3, 10, 6, 9),
          const Radius.circular(3),
        ),
        lamp(800),
      );
    case HomePlace.library:
      final base = const Rect.fromLTRB(-30, -2, 30, 30);
      k
        ..drawRect(base, body)
        ..drawRect(base, edge);
      final dome = Path()
        ..moveTo(-26, -2)
        ..arcToPoint(
          const Offset(26, -2),
          radius: const Radius.elliptical(26, 22),
        );
      k
        ..drawPath(dome, body)
        ..drawPath(dome, edge);
      for (final x in [-18.0, -6.0, 6.0, 18.0]) {
        k.drawLine(Offset(x, 30), Offset(x, 6), edge);
      }
      k.drawCircle(const Offset(0, -12), 4, lamp(500));
    case HomePlace.tavern:
      final house = Path()
        ..moveTo(-30, 28)
        ..lineTo(-30, -4)
        ..lineTo(0, -30)
        ..lineTo(30, -4)
        ..lineTo(30, 28)
        ..close();
      k
        ..drawPath(house, body)
        ..drawPath(house, edge);
      k.drawRect(const Rect.fromLTWH(-20, 2, 12, 11), lamp());
      k.drawRect(const Rect.fromLTWH(8, 2, 12, 11), lamp(900));
      k.drawPath(
        Path()
          ..moveTo(-6, 28)
          ..lineTo(-6, 16)
          ..lineTo(6, 16)
          ..lineTo(6, 28),
        edge,
      );
      // Fumo del camino: sale e svanisce (1,6 s).
      final s = (t / 1600) % 1;
      k.drawCircle(
        Offset(18, -26 - 34 * s),
        3,
        _fill(ink.line.withValues(alpha: 0.5 * (1 - s))),
      );
    case HomePlace.table:
      final top = Rect.fromCenter(center: Offset.zero, width: 68, height: 36);
      k
        ..drawOval(top, body)
        ..drawOval(top, edge);
      k.drawPath(
        Path()
          ..moveTo(0, -12)
          ..lineTo(11, 6)
          ..lineTo(-11, 6)
          ..close(),
        _stroke(ink.gold),
      );
      final seat = _fill(ink.line.withValues(alpha: 0.7));
      for (final o in const [
        Offset(-40, 2),
        Offset(40, 2),
        Offset(0, -26),
        Offset(0, 26),
      ]) {
        k.drawCircle(o, 5, seat);
      }
    case HomePlace.forge:
      const base = Rect.fromLTRB(-26, 0, 26, 22);
      const chimney = Rect.fromLTRB(10, -24, 20, 0);
      k
        ..drawRect(base, body)
        ..drawRect(base, edge)
        ..drawRect(chimney, body)
        ..drawRect(chimney, edge);
      k.drawPath(
        Path()
          ..moveTo(-16, 10)
          ..lineTo(4, 10)
          ..lineTo(0, 4)
          ..lineTo(-12, 4)
          ..close(),
        _fill(mapFire.withValues(alpha: flicker(t, 200))),
      );
      // Tre scintille che salgono dal camino, sfasate.
      for (final (dx, delay, color) in [
        (15.0, 0.0, mapSpark),
        (12.0, 600.0, mapFire),
        (18.0, 1100.0, mapSpark),
      ]) {
        final s = ((t + delay) / 1600) % 1;
        final a = s < 0.2 ? s / 0.2 : 1 - s;
        k.drawCircle(
          Offset(dx, -28 - 34 * s),
          2.2,
          _fill(color.withValues(alpha: a.clamp(0.0, 1.0))),
        );
      }
  }
}
