// Simboli delle classi, parte 2 (Q11-4, 09/12/2026): Mago, Monaco, Paladino, Ranger,
// Stregone, Warlock (occhio del patrono che si apre, si chiude e guarda).
// Stesse regole della parte 1 (class_symbols_a.dart): centro nell'origine, lato 2 × r,
// t in ms, un solo colore. Se un simbolo si legge male: cambiare qui le coordinate.
import 'dart:math' as math;
import 'dart:ui';

Paint _line(Color c, double w) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round
  ..color = c;

/// Mago: cerchio arcano con un triangolo che gira piano.
void wizardSymbol(Canvas k, double r, double t, Color c) {
  k.drawCircle(Offset.zero, r * 0.88, _line(c, r * 0.07));
  k.drawCircle(Offset.zero, r * 0.68, _line(c, r * 0.04));
  final a0 = t / 8000;
  final tri = Path();
  for (var i = 0; i < 3; i++) {
    final a = a0 + i * 2 * math.pi / 3 - math.pi / 2;
    final o = Offset(math.cos(a), math.sin(a)) * r * 0.68;
    i == 0 ? tri.moveTo(o.dx, o.dy) : tri.lineTo(o.dx, o.dy);
  }
  k.drawPath(tri..close(), _line(c, r * 0.07));
}

/// Monaco: onda che scorre.
void monkSymbol(Canvas k, double r, double t, Color c) {
  final ph = t / 500;
  for (final y in [-0.3, 0.3]) {
    final p = Path();
    for (var i = 0; i <= 20; i++) {
      final x = -r * 0.9 + i * r * 0.09;
      final yy = r * y + r * 0.18 * math.sin(i / 3 + ph + y * 4);
      i == 0 ? p.moveTo(x, yy) : p.lineTo(x, yy);
    }
    k.drawPath(p, _line(c, r * 0.1));
  }
}

/// Paladino: scudo con due ali che si aprono piano.
void paladinSymbol(Canvas k, double r, double t, Color c) {
  final open = 0.1 * math.sin(t / 1000);
  final p = _line(c, r * 0.09);
  final shield = Path()
    ..moveTo(-r * 0.35, -r * 0.5)
    ..lineTo(r * 0.35, -r * 0.5)
    ..lineTo(r * 0.32, r * 0.1)
    ..quadraticBezierTo(r * 0.2, r * 0.45, 0, r * 0.6)
    ..quadraticBezierTo(-r * 0.2, r * 0.45, -r * 0.32, r * 0.1)
    ..close();
  k.drawPath(shield, p);
  for (final s in [-1.0, 1.0]) {
    k.save();
    k.rotate(-s * open);
    for (var i = 0; i < 3; i++) {
      k.drawLine(
        Offset(s * r * 0.42, -r * (0.35 - i * 0.2)),
        Offset(s * r * (0.95 - i * 0.12), -r * (0.6 - i * 0.2)),
        p,
      );
    }
    k.restore();
  }
}

/// Ranger: freccia che vibra.
void rangerSymbol(Canvas k, double r, double t, Color c) {
  final dx = r * 0.05 * math.sin(t / 160) * (((t / 2400) % 1) < 0.25 ? 1 : 0);
  k.save();
  k.translate(dx, 0);
  k.rotate(-math.pi / 4);
  final p = _line(c, r * 0.09);
  k.drawLine(Offset(0, r * 0.95), Offset(0, -r * 0.75), p);
  k.drawPath(
    Path()
      ..moveTo(-r * 0.22, -r * 0.55)
      ..lineTo(0, -r * 0.95)
      ..lineTo(r * 0.22, -r * 0.55),
    p,
  );
  for (final y in [0.6, 0.8]) {
    k.drawLine(Offset(0, r * (y - 0.15)), Offset(-r * 0.22, r * y), p);
    k.drawLine(Offset(0, r * (y - 0.15)), Offset(r * 0.22, r * y), p);
  }
  k.restore();
}

/// Stregone: scaglie di drago che brillano una alla volta.
void sorcererSymbol(Canvas k, double r, double t, Color c) {
  final lit = ((t / 600) % 5).floor();
  var n = 0;
  for (var row = 0; row < 2; row++) {
    for (var col = -1; col <= 1; col++) {
      if (row == 1 && col == 1) continue;
      final x = col * r * 0.5 + (row == 1 ? r * 0.25 : 0);
      final y = -r * 0.3 + row * r * 0.5;
      final s = Path()
        ..moveTo(x - r * 0.25, y - r * 0.15)
        ..quadraticBezierTo(x, y + r * 0.55, x + r * 0.25, y - r * 0.15);
      k.drawPath(s, _line(c, r * 0.08));
      if (n == lit) {
        k.drawCircle(Offset(x, y + r * 0.1), r * 0.07, Paint()..color = c);
      }
      n++;
    }
  }
}

/// Warlock: occhio del patrono che si chiude ogni tanto e guarda a destra e a sinistra.
void warlockSymbol(Canvas k, double r, double t, Color c) {
  final cyc = (t / 6000) % 1;
  final open = cyc > 0.88 && cyc < 0.96 ? 0.15 : 1.0;
  final look = math.sin(t / 1700) * r * 0.22;
  k.drawOval(
    Rect.fromCenter(center: Offset.zero, width: r * 1.9, height: r * 0.8),
    _line(c, r * 0.07),
  );
  k.save();
  k.scale(1, open);
  k.drawOval(
    Rect.fromCenter(center: Offset.zero, width: r * 1.3, height: r * 0.6),
    Paint()..color = c.withValues(alpha: 0.25),
  );
  k.drawCircle(Offset(look, 0), r * 0.2, Paint()..color = c);
  k.restore();
}
