// Q11-5 (09/12/2026) — BORDI decorati delle pagine per ogni classe (tabella del proprietario):
// Barbaro braci, Chierico raggi, Druido rami e foglie, Guerriero rivetti e catene, Ladro
// fumo, Mago rune, Monaco nuvole, Paladino aura, Ranger foglie e piume, Stregone scaglie,
// Warlock tentacoli. Il Bardo resta com'è (approvato).
// Solo in una striscia stretta ai lati (classBorderWidth): mai sotto titoli o testi, che
// partono più all'interno (margine di pagina di atlas_layout.dart, almeno 16 px).
// Disegno fermo, una volta sola (class_decor_layer.dart): niente costo per fotogramma.
// Se i bordi sono troppo forti: _a qui sotto.
import 'dart:math' as math;
import 'dart:ui';
import '../../../theme/atlas_style.dart';
import '../style_scenes/style_scene.dart';

const double _a = .32;

/// Larghezza della striscia dei bordi (px) per una pagina larga [w].
double classBorderWidth(double w) => w < 600 ? 12 : 20;

/// Disegna i bordi di [style] sul lato sinistro e, a specchio, sul destro.
void paintClassBorders(Canvas k, Size s, String style, Color ink) {
  final bw = classBorderWidth(s.width);
  for (final mirror in [false, true]) {
    k.save();
    if (mirror) {
      k
        ..translate(s.width, s.height)
        ..scale(-1, -1); // lato destro: ruotato, così i motivi non sono in fila
    }
    _side(k, s.height, bw, style, ink);
    k.restore();
  }
}

void _side(Canvas k, double h, double bw, String style, Color ink) {
  final line = stroke(sceneInk(ink, _a), 1.2);
  final soft = fill(sceneInk(ink, _a * .6));
  void each(double step, void Function(double y, int i) draw) {
    var i = 0;
    for (var y = step / 2; y < h; y += step) {
      draw(y, i++);
    }
  }

  switch (style) {
    case styleBarbarian: // braci: rombi piccoli a altezze diverse
      each(46, (y, i) {
        final x = bw * (.3 + (i % 3) * .2), r = 2.0 + i % 2;
        k.drawPath(_diamond(Offset(x, y), r), soft);
      });
    case styleCleric: // raggi dal bordo
      each(28, (y, i) => k.drawLine(Offset(0, y), Offset(bw * (i.isEven ? .9 : .55), y), line));
    case styleDruid: // ramo ondulato con foglie
      final p = Path()..moveTo(bw * .4, 0);
      for (var y = 0.0; y <= h; y += 6) {
        p.lineTo(bw * (.4 + .2 * math.sin(y / 30)), y);
      }
      k.drawPath(p, line);
      each(60, (y, i) => k.drawOval(
          Rect.fromCenter(center: Offset(bw * (.4 + .2 * math.sin(y / 30)) + 4, y), width: 8, height: 4), soft));
    case styleFighter: // rivetti e anelli di catena
      k.drawLine(Offset(bw * .8, 0), Offset(bw * .8, h), line);
      each(36, (y, i) => i.isEven
          ? k.drawCircle(Offset(bw * .4, y), 2.4, soft)
          : k.drawOval(Rect.fromCenter(center: Offset(bw * .4, y), width: 6, height: 14), line));
    case styleRogue: // fumo: volute
      each(70, (y, i) {
        final p = Path()
          ..moveTo(0, y)
          ..quadraticBezierTo(bw, y - 14, bw * .3, y - 28)
          ..quadraticBezierTo(-bw * .2, y - 40, bw * .6, y - 54);
        k.drawPath(p, line);
      });
    case styleWizard: // rune piccole in colonna
      each(34, (y, i) {
        final c = Offset(bw * .5, y);
        k
          ..drawLine(c.translate(0, -6), c.translate(0, 6), line)
          ..drawLine(c.translate(-3, (i % 3 - 1) * 4.0), c.translate(3, (i % 3 - 1) * -3.0), line);
      });
    case styleMonk: // nuvole: archi a festone
      each(22, (y, i) => k.drawArc(
          Rect.fromCenter(center: Offset(0, y), width: bw * 1.4, height: 20), -math.pi / 2, math.pi, false, line));
    case stylePaladin: // aura: banda di luce che sfuma verso l'interno
      k.drawRect(
        Rect.fromLTWH(0, 0, bw, h),
        Paint()
          ..shader = Gradient.linear(
              Offset.zero, Offset(bw, 0), [sceneInk(ink, _a * .7), sceneInk(ink, 0)]),
      );
    case styleRanger: // foglie e piume inclinate
      each(40, (y, i) {
        k.save();
        k.translate(bw * .5, y);
        k.rotate(i.isEven ? -.6 : .5);
        k.drawOval(Rect.fromCenter(center: Offset.zero, width: 4, height: i.isEven ? 12 : 16), i.isEven ? soft : line);
        if (i.isOdd) k.drawLine(const Offset(0, -8), const Offset(0, 8), line);
        k.restore();
      });
    case styleSorcerer: // scaglie: semicerchi sovrapposti
      each(12, (y, i) => k.drawArc(Rect.fromCenter(center: Offset(bw * (i.isEven ? .35 : .65), y), width: 10, height: 10),
          0, math.pi, false, line));
    case styleWarlock: // tentacoli che si arricciano dal bordo
      each(120, (y, i) {
        final p = Path()
          ..moveTo(0, y - 30)
          ..cubicTo(bw * 1.2, y - 18, -bw * .2, y + 6, bw * .8, y + 18)
          ..quadraticBezierTo(bw * 1.1, y + 26, bw * .6, y + 28);
        k.drawPath(p, stroke(sceneInk(ink, _a), 2.2));
      });
  }
}

Path _diamond(Offset c, double r) => Path()
  ..moveTo(c.dx, c.dy - r * 1.6)
  ..lineTo(c.dx + r, c.dy)
  ..lineTo(c.dx, c.dy + r * 1.6)
  ..lineTo(c.dx - r, c.dy)
  ..close();
