// MODULO CONDIVISO — icone dei LUOGHI di Atlas (correzioni del 09/12/2026, punto 4):
// Mappa, Taverna, Tavolo, Biblioteca, Torre. Disegni a linee in un quadrato 24 × 24,
// semplificati dai disegni della mappa della Home (home/presentation/map/map_places.dart)
// perché a 24 px quei dettagli non si leggono. Un solo colore (quello della voce: attiva
// o spenta). Usate dalla navigazione e dalla "Home a elenco".
// Se un'icona è storta: cambiare le coordinate qui (unità del quadrato 24 × 24).
import 'package:flutter/widgets.dart';

enum PlaceGlyph { map, tavern, table, library, tower }

class PlaceGlyphIcon extends StatelessWidget {
  const PlaceGlyphIcon(this.glyph, {super.key, required this.color, this.size = 24});

  final PlaceGlyph glyph;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: CustomPaint(size: Size.square(size), painter: _GlyphPainter(glyph, color)),
      );
}

class _GlyphPainter extends CustomPainter {
  _GlyphPainter(this.glyph, this.color);

  final PlaceGlyph glyph;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..color = color;
    final fill = Paint()..color = color;
    Path poly(List<double> p) {
      final path = Path()..moveTo(p[0], p[1]);
      for (var i = 2; i < p.length; i += 2) {
        path.lineTo(p[i], p[i + 1]);
      }
      return path..close();
    }

    switch (glyph) {
      case PlaceGlyph.map: // mappa piegata in tre
        canvas
          ..drawPath(poly([3, 6, 9, 4, 15, 6, 21, 4, 21, 18, 15, 20, 9, 18, 3, 20]), line)
          ..drawLine(const Offset(9, 4), const Offset(9, 18), line)
          ..drawLine(const Offset(15, 6), const Offset(15, 20), line);
      case PlaceGlyph.tavern: // casa con due finestre accese
        canvas
          ..drawPath(Path()..moveTo(3, 11)..lineTo(12, 4)..lineTo(21, 11), line)
          ..drawRect(const Rect.fromLTRB(5, 11, 19, 20), line)
          ..drawRect(const Rect.fromLTRB(10.5, 15, 13.5, 20), line)
          ..drawRect(const Rect.fromLTRB(7, 12.8, 9.4, 15), fill)
          ..drawRect(const Rect.fromLTRB(14.6, 12.8, 17, 15), fill);
      case PlaceGlyph.table: // tavolo rotondo con il d20 e quattro posti
        canvas
          ..drawOval(const Rect.fromLTRB(4, 9, 20, 17), line)
          ..drawPath(poly([12, 10.6, 9.8, 15, 14.2, 15]), line);
        for (final o in const [Offset(2, 13), Offset(22, 13), Offset(12, 5.6), Offset(12, 20.4)]) {
          canvas.drawCircle(o, 1.4, fill);
        }
      case PlaceGlyph.library: // cupola con colonne
        canvas
          ..drawArc(const Rect.fromLTRB(4, 3, 20, 19), 3.1416, 3.1416, false, line)
          ..drawRect(const Rect.fromLTRB(4, 11, 20, 20), line)
          ..drawCircle(const Offset(12, 6.6), 1.2, fill);
        for (final x in const [8.0, 12.0, 16.0]) {
          canvas.drawLine(Offset(x, 13.5), Offset(x, 18), line);
        }
      case PlaceGlyph.tower: // torre con tetto a punta e finestra
        canvas
          ..drawPath(poly([9, 21, 10, 10, 14, 10, 15, 21]), line)
          ..drawPath(poly([8, 10, 12, 2.5, 16, 10]), line)
          ..drawRect(const Rect.fromLTRB(11.2, 13, 12.8, 15.6), fill);
    }
  }

  @override
  bool shouldRepaint(_GlyphPainter old) => old.glyph != glyph || old.color != color;
}
