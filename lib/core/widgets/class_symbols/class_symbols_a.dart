// Simboli delle classi, parte 1 (Q11-4, 09/12/2026): Barbaro, Bardo, Chierico, Druido,
// Guerriero, Ladro. Disegnati con linee in un quadrato di lato 2 × [r] intorno al centro
// (canvas già spostato lì); [t] = tempo in ms per i piccoli movimenti (fermo con
// "Riduci animazioni": t costante). Colore unico [c] (accento dello stile).
// Li usano la mappa della Home e, in Q11-5, il simbolo grande degli stili.
// Se un simbolo si legge male: cambiare qui le coordinate (frazioni di r).
import 'dart:math' as math;
import 'dart:ui';

Paint _line(Color c, double w) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round
  ..color = c;

/// Barbaro: tre artigli che graffiano (si allungano piano).
void barbarianSymbol(Canvas k, double r, double t, Color c) {
  final grow = 0.85 + 0.15 * math.sin(t / 900);
  final p = _line(c, r * 0.12);
  for (var i = -1; i <= 1; i++) {
    final x = i * r * 0.42;
    k.drawPath(
      Path()
        ..moveTo(x - r * 0.25, -r * 0.8 * grow)
        ..quadraticBezierTo(x + r * 0.2, 0, x + r * 0.05, r * 0.8 * grow),
      p,
    );
  }
}

/// Bardo: due note che ondeggiano.
void bardSymbol(Canvas k, double r, double t, Color c) {
  final dy = r * 0.08 * math.sin(t / 700);
  final p = _line(c, r * 0.1);
  final head = Paint()..color = c;
  k.drawOval(
    Rect.fromCenter(
      center: Offset(-r * 0.45, r * 0.45 + dy),
      width: r * 0.42,
      height: r * 0.3,
    ),
    head,
  );
  k.drawOval(
    Rect.fromCenter(
      center: Offset(r * 0.4, r * 0.3 - dy),
      width: r * 0.42,
      height: r * 0.3,
    ),
    head,
  );
  k.drawLine(
    Offset(-r * 0.26, r * 0.42 + dy),
    Offset(-r * 0.26, -r * 0.6 + dy),
    p,
  );
  k.drawLine(
    Offset(r * 0.59, r * 0.27 - dy),
    Offset(r * 0.59, -r * 0.75 - dy),
    p,
  );
  k.drawLine(
    Offset(-r * 0.26, -r * 0.6 + dy),
    Offset(r * 0.59, -r * 0.75 - dy),
    _line(c, r * 0.16),
  );
}

/// Chierico: sole sacro con i raggi che girano piano.
void clericSymbol(Canvas k, double r, double t, Color c) {
  k.drawCircle(Offset.zero, r * 0.32, _line(c, r * 0.1));
  final p = _line(c, r * 0.08);
  final a0 = t / 6000;
  for (var i = 0; i < 8; i++) {
    final a = a0 + i * math.pi / 4;
    final len = i.isEven ? 0.92 : 0.7;
    k.drawLine(
      Offset(math.cos(a), math.sin(a)) * r * 0.48,
      Offset(math.cos(a), math.sin(a)) * r * len,
      p,
    );
  }
}

/// Druido: foglia con la nervatura, ondeggia.
void druidSymbol(Canvas k, double r, double t, Color c) {
  k.save();
  k.rotate(0.12 * math.sin(t / 1100));
  final leaf = Path()
    ..moveTo(0, r * 0.85)
    ..quadraticBezierTo(-r * 0.95, -r * 0.1, 0, -r * 0.85)
    ..quadraticBezierTo(r * 0.95, -r * 0.1, 0, r * 0.85);
  k.drawPath(leaf, _line(c, r * 0.1));
  final vein = _line(c, r * 0.06);
  k.drawLine(Offset(0, r * 0.85), Offset(0, -r * 0.6), vein);
  for (final y in [0.25, -0.15]) {
    k.drawLine(Offset(0, r * y), Offset(-r * 0.3, r * (y - 0.25)), vein);
    k.drawLine(Offset(0, r * y), Offset(r * 0.3, r * (y - 0.25)), vein);
  }
  k.restore();
}

/// Guerriero: scudo con la spada dietro; luccichio sulla lama.
void fighterSymbol(Canvas k, double r, double t, Color c) {
  final p = _line(c, r * 0.1);
  k.drawLine(Offset(0, -r * 0.95), Offset(0, r * 0.95), p);
  k.drawLine(Offset(-r * 0.3, r * 0.62), Offset(r * 0.3, r * 0.62), p);
  final shield = Path()
    ..moveTo(-r * 0.55, -r * 0.5)
    ..lineTo(r * 0.55, -r * 0.5)
    ..lineTo(r * 0.5, r * 0.05)
    ..quadraticBezierTo(r * 0.35, r * 0.4, 0, r * 0.5)
    ..quadraticBezierTo(-r * 0.35, r * 0.4, -r * 0.5, r * 0.05)
    ..close();
  k.drawPath(shield, p);
  final g = (t / 2600) % 1;
  if (g < 0.3) {
    k.drawCircle(
      Offset(0, -r * (0.95 - g * 1.2)),
      r * 0.07,
      Paint()..color = c,
    );
  }
}

/// Ladro: pugnale inclinato con un lampo che scorre sulla lama.
void rogueSymbol(Canvas k, double r, double t, Color c) {
  k.save();
  k.rotate(-math.pi / 5);
  final blade = Path()
    ..moveTo(0, -r * 0.95)
    ..lineTo(r * 0.16, r * 0.2)
    ..lineTo(-r * 0.16, r * 0.2)
    ..close();
  k.drawPath(blade, _line(c, r * 0.08));
  k.drawLine(
    Offset(-r * 0.4, r * 0.25),
    Offset(r * 0.4, r * 0.25),
    _line(c, r * 0.12),
  );
  k.drawLine(Offset(0, r * 0.3), Offset(0, r * 0.8), _line(c, r * 0.14));
  final g = (t / 2200) % 1;
  if (g < 0.35) {
    k.drawCircle(Offset(0, -r * (0.8 - g * 2.5)), r * 0.06, Paint()..color = c);
  }
  k.restore();
}
